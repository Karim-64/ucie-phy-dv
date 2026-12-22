#!/usr/bin/env python3
"""Production-Grade Python UVM Regression Runner for QuestaSim.

Features:
  - Compile once (vlib -> vlog -> vopt), simulate many in parallel.
  - Isolated per-job run directories with unique seeds and plusargs.
  - Pluggable RunnerBackend abstraction (local ThreadPoolExecutor by default;
    easy to extend for LSF/Slurm farm dispatch).
  - Automated log parsing with UVM/SVA failure signature bucketing.
  - One-command GUI/waveform repro generation for failing (test, seed) pairs.
  - Optional code/functional coverage collection, vcover merge, and reporting.
  - Machine-readable JSON summary report (summary.json) for CI integration.
"""

from __future__ import annotations

import abc
import argparse
import json
import logging
import random
import re
import shlex
import subprocess
import sys
import time
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("uvm_regress")


# ---------------------------------------------------------------------------
# Data Models
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class SimJob:
    test_name: str
    seed: int
    plusargs: list[str] = field(default_factory=list)
    timeout_sec: int = 300


@dataclass(frozen=True)
class RegressionConfig:
    top_module: str
    compile_file: Path
    config_dir: Path
    default_timeout_sec: int
    vlog_opts: list[str]
    vopt_opts: list[str]
    vsim_opts: list[str]
    jobs: list[SimJob]
    dut_module: str | None = None
    dut_instance: str | None = None


@dataclass
class SimResult:
    job: SimJob
    status: str  # PASS | FAIL | TIMEOUT
    duration_sec: float
    log_path: Path
    ucdb_path: Path | None
    reason: str = ""
    failure_signature: str = ""
    repro_cmd: str = ""
    repro_visualizer_cmd: str = ""


# ---------------------------------------------------------------------------
# Configuration Loading
# ---------------------------------------------------------------------------


def load_config(
    config_path: Path,
    test_filter: str | None = None,
    seed_override: int | None = None,
    dut_module_override: str | None = None,
    dut_instance_override: str | None = None,
) -> RegressionConfig:
    """Parse and validate the JSON regression testlist."""
    if not config_path.is_file():
        raise FileNotFoundError(f"Regression config not found: {config_path}")

    raw: dict[str, Any] = json.loads(config_path.read_text(encoding="utf-8"))

    for required_key in ("top_module", "compile_file", "tests"):
        if required_key not in raw:
            raise ValueError(f"Missing required key '{required_key}' in {config_path}")

    top_module: str = str(raw["top_module"])
    compile_file: Path = (config_path.parent / raw["compile_file"]).resolve()
    default_timeout: int = int(raw.get("default_timeout_sec", 300))
    dut_module_raw = dut_module_override if dut_module_override is not None else raw.get("dut_module")
    dut_instance_raw = (
        dut_instance_override if dut_instance_override is not None else raw.get("dut_instance")
    )
    dut_module: str | None = str(dut_module_raw).strip() if dut_module_raw else None
    dut_instance: str | None = str(dut_instance_raw).strip() if dut_instance_raw else None

    if not compile_file.is_file():
        raise FileNotFoundError(f"Compile file list not found: {compile_file}")

    vlog_opts: list[str] = list(raw.get("vlog_opts", []))
    vopt_opts: list[str] = list(raw.get("vopt_opts", []))
    vsim_opts: list[str] = list(raw.get("vsim_opts", []))

    jobs: list[SimJob] = []
    for entry in raw.get("tests", []):
        name: str = str(entry["name"])
        if test_filter and test_filter not in name:
            continue

        plusargs: list[str] = list(entry.get("plusargs", []))
        timeout_sec: int = int(entry.get("timeout_sec", default_timeout))

        if seed_override is not None:
            seeds = [seed_override]
        else:
            seeds = [int(s) for s in entry.get("seeds", [])]
            num_rand = int(entry.get("num_random_seeds", 0))
            seeds.extend(random.randint(1, 2**31 - 1) for _ in range(num_rand))

        for seed in seeds:
            jobs.append(
                SimJob(
                    test_name=name,
                    seed=seed,
                    plusargs=plusargs,
                    timeout_sec=timeout_sec,
                )
            )

    if not jobs:
        raise ValueError("No simulation jobs matched your configuration/filter.")

    return RegressionConfig(
        top_module=top_module,
        compile_file=compile_file,
        config_dir=config_path.parent.resolve(),
        default_timeout_sec=default_timeout,
        vlog_opts=vlog_opts,
        vopt_opts=vopt_opts,
        vsim_opts=vsim_opts,
        jobs=jobs,
        dut_module=dut_module,
        dut_instance=dut_instance,
    )


# ---------------------------------------------------------------------------
# Subprocess & Log Parsing Helpers
# ---------------------------------------------------------------------------


def run_cmd(
    cmd: list[str],
    cwd: Path,
    log_file: Path,
    timeout: int | None = None,
    append: bool = False,
) -> int:
    """Execute a shell command and redirect combined stdout/stderr to log_file."""
    mode = "a" if append else "w"
    with log_file.open(mode, encoding="utf-8") as fh:
        if append:
            fh.write("\n" + "=" * 78 + "\n")
        fh.write(f"# CMD: {shlex.join(cmd)}\n# CWD: {cwd}\n\n")
        fh.flush()
        proc = subprocess.run(
            cmd,
            cwd=cwd,
            stdout=fh,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
    return proc.returncode


SIGNATURE_PATTERNS: list[re.Pattern[str]] = [
    re.compile(r"^(UVM_FATAL\s+@\s*\S+\s*:\s*.*)$"),
    re.compile(r"^(UVM_ERROR\s+@\s*\S+\s*:\s*.*)$"),
    re.compile(r"^(\*\*\s*Fatal:.*)$"),
    re.compile(r"^(\*\*\s*Error(?:\s*\([^)]+\))?:.*)$"),
]


def normalize_signature(line: str) -> str:
    """Strip timestamps and volatile memory/cycle numbers so identical bugs bucket together."""
    cleaned = re.sub(r"@\s*[0-9]+(?:\.[0-9]+)?\s*(?:fs|ps|ns|us|ms|s)?", "@ <TIME>", line)
    cleaned = re.sub(r"\b0x[0-9a-fA-F]+\b", "<HEX>", cleaned)
    return cleaned.strip()


def extract_first_signature(text: str) -> str:
    """Return a normalized signature of the first error/fatal line in sim.log."""
    for raw_line in text.splitlines():
        line = raw_line.strip().lstrip("#").strip()
        for pattern in SIGNATURE_PATTERNS:
            if pattern.match(line):
                return normalize_signature(line)
    return "Unknown failure signature (inspect sim.log)"


def parse_uvm_log(log_path: Path) -> tuple[bool, str, str]:
    """Parse a QuestaSim UVM log and return (passed, reason, signature)."""
    if not log_path.is_file():
        return False, "Missing sim.log", "Missing sim.log"

    text = log_path.read_text(encoding="utf-8", errors="ignore")

    if "** Fatal:" in text or "** Error:" in text:
        return False, "Simulator Error/Fatal", extract_first_signature(text)

    err_match = re.search(r"UVM_ERROR\s*:\s*(\d+)", text)
    fat_match = re.search(r"UVM_FATAL\s*:\s*(\d+)", text)

    if not err_match or not fat_match:
        return (
            False,
            "Missing UVM report summary",
            extract_first_signature(text),
        )

    uvm_errors = int(err_match.group(1))
    uvm_fatals = int(fat_match.group(1))

    if uvm_errors > 0 or uvm_fatals > 0:
        return (
            False,
            f"UVM_ERROR={uvm_errors}, UVM_FATAL={uvm_fatals}",
            extract_first_signature(text),
        )

    return True, "OK", ""


def _display_path(path: Path) -> str:
    """Return a clean CWD-relative POSIX path when under CWD, else the full path."""
    try:
        return path.resolve().relative_to(Path.cwd().resolve()).as_posix()
    except ValueError:
        return str(path)


def _extract_designfile(vopt_opts: list[str]) -> str | None:
    """Extract the +designfile=<name> argument from vopt_opts, if configured."""
    for opt in vopt_opts:
        match = re.search(r"\+designfile=([^+\s]+)", opt)
        if match:
            return match.group(1)
    return None


def _extract_wavefile(vsim_opts: list[str]) -> str | None:
    """Extract the +wavefile=<name> argument from -qwavedb in vsim_opts, if configured."""
    for opt in vsim_opts:
        if opt.startswith("-qwavedb"):
            match = re.search(r"\+wavefile=([^+\s]+)", opt)
            return match.group(1) if match else "qwave.db"
    return None


def _find_dump_do(config_dir: Path) -> Path | None:
    """Locate dump.do (or legacy dump_waves.do) next to regress_list.json."""
    for candidate in ("dump.do", "dump_waves.do"):
        path = config_dir / candidate
        if path.is_file():
            return path
    return None


def build_repro_cmd(
    job: SimJob,
    work_lib: Path,
    top_module: str,
    vsim_opts: list[str],
    gui: bool = True,
) -> str:
    """Build a copy-pasteable Questa GUI (vsim) command for waveform debugging."""
    mode_flag = "-gui" if gui else "-c"
    do_cmd = "log -r /*; run -all" if gui else "log -r /*; run -all; quit -f"
    cmd = [
        "vsim",
        mode_flag,
        "-lib",
        _display_path(work_lib),
        f"{top_module}_opt",
        f"+UVM_TESTNAME={job.test_name}",
        "-sv_seed",
        str(job.seed),
        *vsim_opts,
        *job.plusargs,
        "-do",
        do_cmd,
    ]
    return shlex.join(cmd)


def build_visualizer_repro_cmd(
    job: SimJob,
    work_lib: Path,
    run_root: Path,
    run_dir: Path,
    cfg: RegressionConfig,
) -> str:
    """Build a copy-pasteable Questa Visualizer command for waveform debugging.

    Uses instant post-sim viewing (`visualizer -designfile ... -wavefile ...`)
    when design.bin and the job's qwave database exist; otherwise falls back to
    live interactive Visualizer mode (`vsim -visualizer ...`).
    """
    design_name = _extract_designfile(cfg.vopt_opts)
    wave_name = _extract_wavefile(cfg.vsim_opts)
    dump_do = _find_dump_do(cfg.config_dir)

    design_path = (run_root / design_name) if design_name else None
    wave_path = (run_dir / wave_name) if wave_name else None

    if design_path and wave_path and design_path.is_file() and wave_path.is_file():
        cmd = [
            "visualizer",
            "-designfile",
            _display_path(design_path),
            "-wavefile",
            _display_path(wave_path),
        ]
        if dump_do is not None:
            cmd.extend(["-do", _display_path(dump_do)])
        return shlex.join(cmd)

    vis_flag = (
        f"-visualizer={_display_path(design_path)}"
        if (design_path and design_path.is_file())
        else "-visualizer"
    )
    do_cmd = f"do {_display_path(dump_do)}; run -all" if dump_do is not None else "run -all"
    cmd = [
        "vsim",
        vis_flag,
        "-lib",
        _display_path(work_lib),
        f"{cfg.top_module}_opt",
        f"+UVM_TESTNAME={job.test_name}",
        "-sv_seed",
        str(job.seed),
        *cfg.vsim_opts,
        *job.plusargs,
        "-do",
        do_cmd,
    ]
    return shlex.join(cmd)


# ---------------------------------------------------------------------------
# Build Stage (Compile Once)
# ---------------------------------------------------------------------------


def compile_design(
    cfg: RegressionConfig,
    work_lib: Path,
    enable_cov: bool,
) -> None:
    """Run vlib, vlog, and vopt once into the shared work library."""
    work_lib.parent.mkdir(parents=True, exist_ok=True)
    vlib_log = work_lib.parent / "vlib.log"
    vlog_log = work_lib.parent / "compile.log"
    vopt_log = work_lib.parent / "vopt.log"

    if not work_lib.exists():
        log.info("Creating QuestaSim library: %s", work_lib)
        rc = run_cmd(["vlib", str(work_lib)], cwd=work_lib.parent, log_file=vlib_log)
        if rc != 0:
            raise RuntimeError(f"vlib failed (exit {rc}). Check {vlib_log}")

    vlog_cmd = [
        "vlog",
        "-sv",
        "-work",
        str(work_lib),
        "+acc",
        *cfg.vlog_opts,
        "-f",
        str(cfg.compile_file),
    ]
    if enable_cov:
        vlog_cmd.append("+cover=bcesft")

    log.info("Compiling design via %s", cfg.compile_file.name)
    rc = run_cmd(vlog_cmd, cwd=cfg.compile_file.parent, log_file=vlog_log)
    if rc != 0:
        raise RuntimeError(f"vlog failed (exit {rc}). Check {vlog_log}")

    vopt_cmd = [
        "vopt",
        "-work",
        str(work_lib),
        cfg.top_module,
        "+acc",
        *cfg.vopt_opts,
        "-o",
        f"{cfg.top_module}_opt",
    ]
    if enable_cov:
        vopt_cmd.append("+cover=bcesft")

    log.info("Optimizing snapshot %s_opt", cfg.top_module)
    rc = run_cmd(vopt_cmd, cwd=work_lib.parent, log_file=vopt_log)
    if rc != 0:
        raise RuntimeError(f"vopt failed (exit {rc}). Check {vopt_log}")


# ---------------------------------------------------------------------------
# Pluggable Runner Backends
# ---------------------------------------------------------------------------


class RunnerBackend(abc.ABC):
    """Abstract interface for dispatching simulation jobs (local, LSF, Slurm, etc.)."""

    @abc.abstractmethod
    def run_all(
        self,
        cfg: RegressionConfig,
        work_lib: Path,
        run_root: Path,
        enable_cov: bool,
        waves: bool,
        max_workers: int,
    ) -> list[SimResult]:
        """Execute all jobs and return their results."""


class LocalQuestaRunner(RunnerBackend):
    """Runs isolated QuestaSim vsim processes in parallel on the local machine."""

    def _run_one(
        self,
        job: SimJob,
        cfg: RegressionConfig,
        work_lib: Path,
        run_root: Path,
        enable_cov: bool,
        waves: bool,
    ) -> SimResult:
        run_dir = run_root / f"{job.test_name}_seed{job.seed}"
        run_dir.mkdir(parents=True, exist_ok=True)
        log_path = run_dir / "sim.log"
        ucdb_path = (run_dir / "cov.ucdb") if enable_cov else None

        do_steps: list[str] = []
        if waves:
            do_steps.append("log -r /*")
        if enable_cov:
            do_steps.append("coverage save -onexit cov.ucdb")
        do_steps.extend(["run -all", "quit -f"])
        do_str = "; ".join(do_steps)

        cmd = ["vsim", "-c"]
        if enable_cov:
            cmd.append("-coverage")
        cmd.extend(
            [
                "-lib",
                str(work_lib),
                f"{cfg.top_module}_opt",
                f"+UVM_TESTNAME={job.test_name}",
                "-sv_seed",
                str(job.seed),
                *cfg.vsim_opts,
                *job.plusargs,
                "-do",
                do_str,
            ]
        )

        repro_cmd = build_repro_cmd(job, work_lib, cfg.top_module, cfg.vsim_opts, gui=True)

        start = time.monotonic()
        try:
            rc = run_cmd(cmd, cwd=run_dir, log_file=log_path, timeout=job.timeout_sec)
            elapsed = time.monotonic() - start
        except subprocess.TimeoutExpired:
            elapsed = time.monotonic() - start
            repro_vis_cmd = build_visualizer_repro_cmd(job, work_lib, run_root, run_dir, cfg)
            return SimResult(
                job=job,
                status="TIMEOUT",
                duration_sec=elapsed,
                log_path=log_path,
                ucdb_path=None,
                reason=f"Exceeded {job.timeout_sec}s",
                failure_signature=f"TIMEOUT (> {job.timeout_sec}s)",
                repro_cmd=repro_cmd,
                repro_visualizer_cmd=repro_vis_cmd,
            )

        passed, reason, sig = parse_uvm_log(log_path)
        if rc != 0 and passed:
            passed = False
            reason = f"Non-zero exit code ({rc})"
            sig = f"vsim exited with code {rc}"

        repro_vis_cmd = (
            ""
            if passed
            else build_visualizer_repro_cmd(job, work_lib, run_root, run_dir, cfg)
        )

        return SimResult(
            job=job,
            status="PASS" if passed else "FAIL",
            duration_sec=elapsed,
            log_path=log_path,
            ucdb_path=ucdb_path if (ucdb_path and ucdb_path.is_file()) else None,
            reason=reason,
            failure_signature="" if passed else sig,
            repro_cmd="" if passed else repro_cmd,
            repro_visualizer_cmd=repro_vis_cmd,
        )

    def run_all(
        self,
        cfg: RegressionConfig,
        work_lib: Path,
        run_root: Path,
        enable_cov: bool,
        waves: bool,
        max_workers: int,
    ) -> list[SimResult]:
        results: list[SimResult] = []
        with ThreadPoolExecutor(max_workers=max_workers) as pool:
            futures = [
                pool.submit(self._run_one, job, cfg, work_lib, run_root, enable_cov, waves)
                for job in cfg.jobs
            ]
            for fut in as_completed(futures):
                res = fut.result()
                results.append(res)
                log.info(
                    "[%-7s] %s (seed=%d) in %.1fs",
                    res.status,
                    res.job.test_name,
                    res.job.seed,
                    res.duration_sec,
                )
        return results


# ---------------------------------------------------------------------------
# Coverage Merging & Reporting
# ---------------------------------------------------------------------------

_CODE_METRIC_RE = re.compile(
    r"^\s*(Statements|Branches|Conditions|Expressions|FSM States|FSM Transitions|Toggles)"
    r"\s+\d+\s+\d+\s+\d+\s+(?:[\d.]+\s+)?([\d.]+)%",
    re.MULTILINE,
)
_CVG_TOTAL_RE = re.compile(
    r"TOTAL\s+COVERGROUP\s+COVERAGE:\s*([\d.]+)%(?:\s+COVERGROUP\s+TYPES:\s*(\d+))?",
    re.IGNORECASE,
)
_CVG_SUMMARY_ROW_RE = re.compile(
    r"^\s*Covergroups\s+(\d+)\s+\S+\s+\S+\s+\S+\s+([\d.]+)%",
    re.MULTILINE,
)
_ASSERT_ROW_RE = re.compile(r"^\s+(\d+)\s+(\d+)\s*$")


def build_dut_scope_args(
    dut_module: str | None = None, dut_instance: str | None = None
) -> list[str]:
    """Return Questa `vcover report` scope flags (-instance=... or -du=...)."""
    if dut_instance:
        return [f"-instance={dut_instance}"]
    if dut_module:
        du = dut_module if "." in dut_module else f"work.{dut_module}"
        return [f"-du={du}"]
    return []


def parse_cov_report_summary(text: str) -> dict[str, Any]:
    """Extract clean code, functional, and assertion metrics from cov_report.txt."""
    code_metrics: dict[str, float] = {}
    for match in _CODE_METRIC_RE.finditer(text):
        key = match.group(1).lower().replace(" ", "_")
        # Keep the first occurrence (the DUT-scoped code section)
        code_metrics.setdefault(key, float(match.group(2)))

    code_avg = (
        round(sum(code_metrics.values()) / len(code_metrics), 2)
        if code_metrics
        else None
    )

    cvg_match = _CVG_TOTAL_RE.search(text)
    if cvg_match:
        functional_pct = float(cvg_match.group(1))
        covergroup_types = int(cvg_match.group(2)) if cvg_match.group(2) else None
    else:
        cvg_row = _CVG_SUMMARY_ROW_RE.search(text)
        functional_pct = float(cvg_row.group(2)) if cvg_row else None
        covergroup_types = int(cvg_row.group(1)) if cvg_row else None

    assertions_total = 0
    assertions_failed = 0
    assertions_passed = 0
    in_assert_section = False
    for raw_line in text.splitlines():
        stripped = raw_line.strip()
        if stripped.startswith("ASSERTION RESULTS"):
            in_assert_section = True
            continue
        if in_assert_section and (
            stripped.startswith("DIRECTIVE")
            or stripped.startswith("Total Coverage")
            or stripped.startswith("===")
        ):
            in_assert_section = False
            continue
        if in_assert_section:
            row_match = _ASSERT_ROW_RE.match(raw_line)
            if row_match:
                fail_cnt = int(row_match.group(1))
                pass_cnt = int(row_match.group(2))
                assertions_total += 1
                if fail_cnt > 0:
                    assertions_failed += 1
                elif pass_cnt > 0:
                    assertions_passed += 1

    return {
        "code_pct": code_avg,
        "code_metrics": code_metrics,
        "functional_pct": functional_pct,
        "covergroup_types": covergroup_types,
        "assertions_total": assertions_total,
        "assertions_passed": assertions_passed,
        "assertions_failed": assertions_failed,
    }


def _append_section_header(report_txt: Path, title: str, first: bool = False) -> None:
    """Write a readable section banner to cov_report.txt."""
    mode = "w" if first else "a"
    banner = ("" if first else "\n") + "=" * 78 + f"\n>>> {title}\n" + "=" * 78 + "\n"
    with report_txt.open(mode, encoding="utf-8") as fh:
        fh.write(banner)


def merge_coverage(
    results: list[SimResult],
    run_root: Path,
    html_report: bool,
    dut_module: str | None = None,
    dut_instance: str | None = None,
    exclude_do: Path | None = None,
) -> dict[str, Any] | None:
    """Merge all .ucdb databases and generate clean text + 3 separate detailed HTML reports."""
    ucdbs = [str(r.ucdb_path) for r in results if r.ucdb_path is not None]
    if not ucdbs:
        log.warning("No .ucdb coverage files found to merge.")
        return None

    merged_ucdb = run_root / "merged.ucdb"
    report_txt = run_root / "cov_report.txt"
    merge_log = run_root / "vcover.log"
    dut_scope = build_dut_scope_args(dut_module=dut_module, dut_instance=dut_instance)
    scope_label = dut_instance or dut_module or "ALL INSTANCES (set dut_module in regress_list.json to filter)"

    log.info("Merging %d coverage database(s) into %s", len(ucdbs), merged_ucdb)
    rc = run_cmd(["vcover", "merge", str(merged_ucdb), *ucdbs], cwd=run_root, log_file=merge_log)
    if rc != 0:
        log.error("vcover merge failed. Check %s", merge_log)
        return None

    if exclude_do is not None and exclude_do.is_file():
        log.info("Applying coverage exclusions from %s", exclude_do)
        rc_excl = run_cmd(
            [
                "vsim",
                "-c",
                "-viewcov",
                str(merged_ucdb),
                "-do",
                f"do {exclude_do.resolve().as_posix()}; coverage save {merged_ucdb.resolve().as_posix()}; quit -f",
            ],
            cwd=run_root,
            log_file=merge_log,
            append=True,
        )
        if rc_excl != 0:
            log.warning("Coverage exclusion script returned %d. Check %s", rc_excl, merge_log)

    # Clean, executive-readable cov_report.txt (3 focused sections, zero TB noise)
    # Note: QuestaSim ignores -summary with -du=<module> (vcover-17225), so omit -summary for -du.
    code_summary_flag = [] if (dut_module and not dut_instance) else ["-summary"]
    _append_section_header(report_txt, f"1. DUT CODE COVERAGE SUMMARY ({scope_label})", first=True)
    size_before_code = report_txt.stat().st_size
    run_cmd(
        [
            "vcover",
            "report",
            *dut_scope,
            "-code",
            "bcesft",
            *code_summary_flag,
            "-append",
            "-output",
            str(report_txt),
            str(merged_ucdb),
        ],
        cwd=run_root,
        log_file=merge_log,
        append=True,
    )
    if dut_scope and report_txt.stat().st_size == size_before_code:
        log.warning(
            "DUT coverage filter %s produced empty output — verify dut_module/dut_instance spelling.",
            " ".join(dut_scope),
        )

    _append_section_header(report_txt, "2. FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY")
    run_cmd(
        [
            "vcover",
            "report",
            "-cvg",
            "-summary",
            "-append",
            "-output",
            str(report_txt),
            str(merged_ucdb),
        ],
        cwd=run_root,
        log_file=merge_log,
        append=True,
    )

    _append_section_header(report_txt, "3. SVA ASSERTIONS & COVER DIRECTIVES")
    run_cmd(
        [
            "vcover",
            "report",
            "-assert",
            "-directive",
            "-details",
            "-append",
            "-output",
            str(report_txt),
            str(merged_ucdb),
        ],
        cwd=run_root,
        log_file=merge_log,
        append=True,
    )
    log.info("Clean text coverage report written to %s", report_txt)

    if html_report:
        html_targets: list[tuple[str, Path, list[str]]] = [
            (
                "Code Coverage",
                run_root / "cov_html_code",
                ["-html", "-details", "-code", "bcesft", *dut_scope],
            ),
            (
                "Functional Coverage (Covergroups)",
                run_root / "cov_html_cvg",
                ["-html", "-details", "-cvg", "-binrhs"],
            ),
            (
                "Assertions & Directives (SVA)",
                run_root / "cov_html_assert",
                ["-html", "-details", "-assert", "-directive"],
            ),
        ]
        for label, out_dir, flags in html_targets:
            rc_html = run_cmd(
                ["vcover", "report", *flags, "-output", str(out_dir), str(merged_ucdb)],
                cwd=run_root,
                log_file=merge_log,
                append=True,
            )
            if rc_html != 0:
                log.error("vcover %s HTML report failed. Check %s", label, merge_log)
            else:
                log.info("HTML %-34s -> %s", label, out_dir / "index.html")

    if report_txt.is_file():
        return parse_cov_report_summary(report_txt.read_text(encoding="utf-8", errors="ignore"))
    return None


def write_json_summary(
    results: list[SimResult],
    run_root: Path,
    coverage: dict[str, Any] | None = None,
) -> Path:
    """Write a machine-readable JSON summary for CI dashboards or post-processing."""
    summary_path = run_root / "summary.json"
    passed_cnt = sum(1 for r in results if r.status == "PASS")
    failed_cnt = len(results) - passed_cnt

    payload: dict[str, Any] = {
        "total": len(results),
        "passed": passed_cnt,
        "failed": failed_cnt,
    }
    if coverage is not None:
        payload["coverage"] = coverage
    payload["results"] = [
        {
            **asdict(r),
            "log_path": str(r.log_path),
            "ucdb_path": str(r.ucdb_path) if r.ucdb_path else None,
        }
        for r in results
    ]
    summary_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    return summary_path


def print_summary(results: list[SimResult], show_repro: bool) -> int:
    """Print pass/fail table, failure signature buckets, and optional repro commands."""
    print("\n" + "=" * 86)
    print(f"{'TEST NAME':<30} {'SEED':<12} {'STATUS':<8} {'TIME':<8} {'NOTES'}")
    print("-" * 86)

    failures: list[SimResult] = []
    for r in sorted(results, key=lambda x: (x.status == "PASS", x.job.test_name, x.job.seed)):
        if r.status != "PASS":
            failures.append(r)
        print(
            f"{r.job.test_name:<30} {r.job.seed:<12} {r.status:<8} "
            f"{r.duration_sec:>5.1f}s   {r.reason}"
        )

    print("=" * 86)
    print(
        f"Total: {len(results)} | Passed: {len(results) - len(failures)} | "
        f"Failed: {len(failures)}"
    )

    if failures:
        buckets: dict[str, list[SimResult]] = defaultdict(list)
        for fail in failures:
            buckets[fail.failure_signature].append(fail)

        print("\n--- Failure Signature Buckets ---")
        for idx, (sig, items) in enumerate(
            sorted(buckets.items(), key=lambda kv: -len(kv[1])), start=1
        ):
            print(f"  [{idx}] ({len(items)} hit(s)) {sig}")
            for item in items:
                print(f"       -> {item.job.test_name} (seed={item.job.seed}) | {item.log_path}")

        if show_repro:
            print("\n--- One-Command Waveform Repro (Failing Runs) ---")
            for fail in failures:
                print(f"  # {fail.job.test_name} (seed={fail.job.seed})")
                print(f"  [Questa GUI]        {fail.repro_cmd}")
                print(f"  [Questa Visualizer] {fail.repro_visualizer_cmd}\n")

    print()
    return 1 if failures else 0


# ---------------------------------------------------------------------------
# CLI Entry Point
# ---------------------------------------------------------------------------


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Production-grade Python UVM Regression Runner for QuestaSim"
    )
    parser.add_argument(
        "-c",
        "--config",
        type=Path,
        default=Path("regress_list.json"),
        help="Path to declarative JSON testlist (default: regress_list.json)",
    )
    parser.add_argument(
        "-o",
        "--out-dir",
        type=Path,
        default=Path("sim_runs"),
        help="Output directory for work library, logs, and coverage (default: sim_runs)",
    )
    parser.add_argument(
        "-j",
        "--jobs",
        type=int,
        default=4,
        help="Number of parallel vsim workers (default: 4)",
    )
    parser.add_argument(
        "-t",
        "--test",
        type=str,
        default=None,
        help="Run only tests whose name contains this substring",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=None,
        help="Override all seeds and run each matched test once with this exact seed",
    )
    parser.add_argument(
        "--cov",
        action="store_true",
        help="Enable code & functional coverage collection and vcover merge",
    )
    parser.add_argument(
        "--html-cov",
        action="store_true",
        help=(
            "Generate 3 separate detailed HTML reports: cov_html_code/ (DUT code), "
            "cov_html_cvg/ (functional covergroups), and cov_html_assert/ (SVA assertions/covers) "
            "(implies --cov)"
        ),
    )
    parser.add_argument(
        "--dut-module",
        type=str,
        default=None,
        help="Override dut_module for DUT-scoped code coverage (-du=work.<module>)",
    )
    parser.add_argument(
        "--dut-instance",
        type=str,
        default=None,
        help="Override dut_instance for hierarchical DUT code coverage (-instance=<path>)",
    )
    parser.add_argument(
        "--waves",
        action="store_true",
        help="Log waveforms (vsim.wlf) for every run (not recommended for large regressions)",
    )
    parser.add_argument(
        "--skip-compile",
        action="store_true",
        help="Skip vlib/vlog/vopt and reuse the existing compiled work library",
    )
    parser.add_argument(
        "--no-repro",
        action="store_true",
        help="Suppress printing copy-pasteable Questa GUI & Visualizer repro commands for failing runs",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate config and print planned simulation jobs without invoking QuestaSim",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    enable_cov = args.cov or args.html_cov

    if args.jobs < 1:
        log.error("--jobs must be >= 1")
        return 2

    try:
        cfg = load_config(
            args.config.resolve(),
            test_filter=args.test,
            seed_override=args.seed,
            dut_module_override=args.dut_module,
            dut_instance_override=args.dut_instance,
        )
    except (FileNotFoundError, ValueError, json.JSONDecodeError) as exc:
        log.error("Configuration error: %s", exc)
        return 2

    if args.dry_run:
        log.info("Dry-run validated %s (%d job(s)):", args.config, len(cfg.jobs))
        for j in cfg.jobs:
            print(f"  - {j.test_name:<30} seed={j.seed:<12} plusargs={' '.join(j.plusargs)}")
        return 0

    run_root = args.out_dir.resolve()
    work_lib = run_root / "work"

    if not args.skip_compile:
        try:
            compile_design(cfg, work_lib, enable_cov=enable_cov)
        except RuntimeError as exc:
            log.error("%s", exc)
            return 1
    elif not work_lib.exists():
        log.error("--skip-compile was set, but work library does not exist at %s", work_lib)
        return 2

    log.info(
        "Launching %d simulation(s) with %d parallel worker(s)...",
        len(cfg.jobs),
        args.jobs,
    )
    runner: RunnerBackend = LocalQuestaRunner()
    results = runner.run_all(
        cfg=cfg,
        work_lib=work_lib,
        run_root=run_root,
        enable_cov=enable_cov,
        waves=args.waves,
        max_workers=args.jobs,
    )

    coverage_summary: dict[str, Any] | None = None
    if enable_cov:
        coverage_summary = merge_coverage(
            results,
            run_root,
            html_report=args.html_cov,
            dut_module=cfg.dut_module,
            dut_instance=cfg.dut_instance,
            exclude_do=cfg.config_dir / "cov_exclude.do",
        )

    summary_json = write_json_summary(results, run_root, coverage=coverage_summary)
    log.info("JSON summary written to %s", summary_json)

    return print_summary(results, show_repro=not args.no_repro)


if __name__ == "__main__":
    sys.exit(main())
