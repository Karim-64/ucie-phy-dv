#!/usr/bin/env python3
"""Non-blocking Verilator RTL lint summary generator for ucie-phy-dv.

Runs `verilator --lint-only -Wall` across each RTL subsystem and emits a clean
Markdown summary highlighting high-signal verification warnings (LATCH,
UNDRIVEN, MULTIDRIVEN, BLKSEQ, CASEINCOMPLETE, etc.) for DV engineers.
By default exits 0 so informational lint warnings never block pull requests.
"""

from __future__ import annotations

import argparse
import logging
import os
import re
import shutil
import subprocess
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

LOGGER = logging.getLogger("run_rtl_lint")

HIGH_SIGNAL_CODES = frozenset(
    {
        "LATCH",
        "UNDRIVEN",
        "MULTIDRIVEN",
        "BLKSEQ",
        "COMBDLY",
        "UNOPTFLAT",
        "CASEINCOMPLETE",
        "CASEOVERLAP",
        "SELRANGE",
        "MODDUP",
        "ERROR",
    }
)

SUBSYSTEM_DIRS: tuple[tuple[str, str], ...] = (
    ("SB_TX", "rtl/sb/tx"),
    ("SB_RX", "rtl/sb/rx"),
    ("MB_TX", "rtl/mb/tx"),
    ("MB_RX", "rtl/mb/rx"),
    ("Controller", "rtl/controller"),
)

DIAGNOSTIC_RE = re.compile(
    r"^%(?P<severity>Warning|Error)(?:-(?P<code>[A-Z0-9_]+))?:\s+"
    r"(?P<file>[^:\s][^:]*):(?P<line>\d+)(?::\d+)?:\s*(?P<message>.+)$"
)


@dataclass(frozen=True)
class LintFinding:
    """Single parsed Verilator warning or error."""

    subsystem: str
    severity: str
    code: str
    rel_file: str
    line: int
    message: str


@dataclass
class SubsystemLintResult:
    """Aggregated Verilator lint result for one RTL subsystem."""

    name: str
    files_checked: int
    findings: list[LintFinding] = field(default_factory=list)
    raw_errors: int = 0

    @property
    def high_signal_count(self) -> int:
        return sum(
            1
            for item in self.findings
            if item.code in HIGH_SIGNAL_CODES or item.severity == "Error"
        )

    @property
    def warning_count(self) -> int:
        return sum(1 for item in self.findings if item.severity == "Warning")

    @property
    def error_count(self) -> int:
        return sum(1 for item in self.findings if item.severity == "Error")


def default_repo_root() -> Path:
    """Resolve repository root relative to this script."""
    return Path(__file__).resolve().parents[2]


def collect_sv_files(directory: Path) -> list[Path]:
    """Return sorted `.sv` and `.v` files directly or recursively under `directory`."""
    if not directory.exists():
        return []
    files = [
        path
        for path in directory.rglob("*")
        if path.is_file() and path.suffix.lower() in {".sv", ".v"}
    ]
    return sorted(files)


def normalize_rel_path(raw_file: str, repo_root: Path) -> str:
    """Convert diagnostic paths to repository-relative POSIX strings when possible."""
    candidate = Path(raw_file)
    try:
        resolved = candidate.resolve() if candidate.is_absolute() else (repo_root / candidate).resolve()
        return resolved.relative_to(repo_root.resolve()).as_posix()
    except ValueError:
        return raw_file.replace("\\", "/")


def parse_verilator_output(
    output: str, subsystem: str, repo_root: Path
) -> list[LintFinding]:
    """Extract deduplicated Verilator diagnostics from stdout/stderr text."""
    seen: set[tuple[str, str, str, int, str]] = set()
    findings: list[LintFinding] = []
    for raw_line in output.splitlines():
        match = DIAGNOSTIC_RE.match(raw_line.strip())
        if not match:
            continue
        severity = match.group("severity")
        code = match.group("code") or ("ERROR" if severity == "Error" else "WARNING")
        rel_file = normalize_rel_path(match.group("file"), repo_root)
        line_num = int(match.group("line"))
        message = match.group("message").strip()
        key = (severity, code, rel_file, line_num, message)
        if key in seen:
            continue
        seen.add(key)
        findings.append(
            LintFinding(
                subsystem=subsystem,
                severity=severity,
                code=code,
                rel_file=rel_file,
                line=line_num,
                message=message,
            )
        )
    return findings


def lint_subsystem(
    name: str,
    rel_dir: str,
    repo_root: Path,
    pkg_files: list[Path],
    search_dirs: list[Path],
    verilator_bin: str,
) -> SubsystemLintResult:
    """Run `verilator --lint-only` across one subsystem directory."""
    target_dir = repo_root / rel_dir
    sv_files = collect_sv_files(target_dir)
    if not sv_files:
        return SubsystemLintResult(name=name, files_checked=0)

    cmd: list[str] = [
        verilator_bin,
        "--lint-only",
        "-Wall",
        "--timing",
        "-Wno-TIMESCALEMOD",
        "-Wno-DECLFILENAME",
    ]
    for inc_dir in search_dirs:
        if inc_dir.exists():
            cmd.extend(["-y", str(inc_dir), f"-I{inc_dir}"])
    cmd.extend(str(p) for p in pkg_files)
    cmd.extend(str(p) for p in sv_files)

    LOGGER.debug("Running Verilator for %s (%d files)", name, len(sv_files))
    proc = subprocess.run(
        cmd,
        cwd=repo_root,
        capture_output=True,
        text=True,
        check=False,
    )
    combined = f"{proc.stdout}\n{proc.stderr}"
    findings = parse_verilator_output(combined, subsystem=name, repo_root=repo_root)
    return SubsystemLintResult(
        name=name,
        files_checked=len(sv_files),
        findings=findings,
        raw_errors=0 if proc.returncode == 0 else 1,
    )


def format_markdown_summary(
    results: list[SubsystemLintResult], verilator_version: str
) -> str:
    """Build a concise DV-friendly Markdown summary of Verilator lint findings."""
    all_findings = [item for res in results for item in res.findings]
    code_counts = Counter(item.code for item in all_findings)
    high_signal = [
        item
        for item in all_findings
        if item.code in HIGH_SIGNAL_CODES or item.severity == "Error"
    ]

    lines = [
        "## RTL Lint Summary (Verilator — Non-Blocking DV Radar)",
        "",
        f"> **Tool:** `{verilator_version}` | **Mode:** Informational only (does not block PRs)",
        "",
        "### Per-Subsystem Overview",
        "",
        "| Subsystem | RTL Files | High-Signal Alerts | Total Warnings | Parse/Elab Errors |",
        "| :--- | :---: | :---: | :---: | :---: |",
    ]
    for res in results:
        lines.append(
            f"| **{res.name}** | {res.files_checked} | {res.high_signal_count} "
            f"| {res.warning_count} | {res.error_count} |"
        )

    if code_counts:
        lines.extend(
            [
                "",
                "### Top Warning Categories",
                "",
                "| Code | Priority | Count |",
                "| :--- | :---: | :---: |",
            ]
        )
        for code, count in code_counts.most_common(12):
            priority = "High" if code in HIGH_SIGNAL_CODES else "Info"
            lines.append(f"| `{code}` | {priority} | {count} |")

    if high_signal:
        lines.extend(
            [
                "",
                "### High-Signal Findings for DV Review (up to 30)",
                "",
            ]
        )
        for item in high_signal[:30]:
            lines.append(
                f"- **[{item.subsystem}] `{item.code}`** "
                f"`{item.rel_file}:{item.line}` — {item.message}"
            )
        if len(high_signal) > 30:
            lines.append(f"- ... and {len(high_signal) - 30} more high-signal findings.")
    else:
        lines.extend(["", "No high-signal RTL lint alerts detected."])

    return "\n".join(lines) + "\n"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run non-blocking Verilator RTL lint across UCIe PHY subsystems."
    )
    parser.add_argument(
        "--repo-root",
        type=Path,
        default=default_repo_root(),
        help="Path to the repository root (default: auto-detected).",
    )
    parser.add_argument(
        "--summary-file",
        type=Path,
        default=None,
        help="Optional Markdown output path (defaults to $GITHUB_STEP_SUMMARY if set).",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Exit non-zero if any high-signal error/warning is found (default: off).",
    )
    parser.add_argument(
        "-v",
        "--verbose",
        action="store_true",
        help="Enable verbose debug logging.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    logging.basicConfig(
        level=logging.DEBUG if args.verbose else logging.INFO,
        format="%(levelname)s: %(message)s",
    )

    verilator_bin = shutil.which("verilator")
    if verilator_bin is None:
        msg = (
            "## RTL Lint Summary\n\n"
            "Verilator is not installed on this machine; skipping local RTL lint "
            "(runs automatically on GitHub Actions Linux runners).\n"
        )
        LOGGER.warning("verilator not found on PATH; skipping.")
        print(msg)
        return 0

    ver_proc = subprocess.run(
        [verilator_bin, "--version"],
        capture_output=True,
        text=True,
        check=False,
    )
    verilator_version = ver_proc.stdout.strip() or "verilator"

    repo_root = args.repo_root.resolve()
    pkg_files = collect_sv_files(repo_root / "rtl/pkg")
    search_dirs = [
        repo_root / "rtl/pkg",
        repo_root / "rtl/sb/tx",
        repo_root / "rtl/sb/rx",
        repo_root / "rtl/sb/sb_top",
        repo_root / "rtl/mb/tx",
        repo_root / "rtl/mb/rx",
        repo_root / "rtl/mb/mb_top",
        repo_root / "rtl/controller",
        repo_root / "rtl/phy",
    ]

    results = [
        lint_subsystem(
            name=name,
            rel_dir=rel_dir,
            repo_root=repo_root,
            pkg_files=pkg_files,
            search_dirs=search_dirs,
            verilator_bin=verilator_bin,
        )
        for name, rel_dir in SUBSYSTEM_DIRS
    ]

    summary_md = format_markdown_summary(results, verilator_version)
    print(summary_md)

    summary_target = args.summary_file
    if summary_target is None and os.environ.get("GITHUB_STEP_SUMMARY"):
        summary_target = Path(os.environ["GITHUB_STEP_SUMMARY"])
    if summary_target is not None:
        summary_target.parent.mkdir(parents=True, exist_ok=True)
        with summary_target.open("a", encoding="utf-8") as handle:
            handle.write(summary_md + "\n")

    if args.strict and any(res.high_signal_count > 0 for res in results):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
