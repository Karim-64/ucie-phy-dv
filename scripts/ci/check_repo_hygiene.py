#!/usr/bin/env python3
"""Repository hygiene checker for ucie-phy-dv.

Scans tracked files (`git ls-files`) and fails if simulator build artifacts,
heavy `sim_runs/` dumps, Python caches, OS/Office lock files, or accidental
duplicate copies like `Foo (5).sv` are committed to git.
"""

from __future__ import annotations

import argparse
import logging
import os
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

LOGGER = logging.getLogger("check_repo_hygiene")

ALLOWED_SIM_RUN_FILES = frozenset({"summary.json", "cov_report.txt", "summary.md"})

FORBIDDEN_DIR_NAMES = frozenset(
    {
        "work",
        "simv.daidir",
        "csrc",
        "xcelium.d",
        "INCA_libs",
        "cov_work",
        "cov_html",
        "cov_html_code",
        "cov_html_cvg",
        "cov_html_assert",
        "__pycache__",
        ".pytest_cache",
    }
)

FORBIDDEN_EXACT_NAMES = frozenset(
    {
        "simv",
        "transcript",
        "modelsim.ini",
        "design.bin",
        "qwave.db",
        "vsim.dbg",
        "ucli.key",
        ".DS_Store",
        "Thumbs.db",
        "desktop.ini",
    }
)

FORBIDDEN_EXTENSIONS = frozenset(
    {
        ".wlf",
        ".ucdb",
        ".vstf",
        ".vcd",
        ".fsdb",
        ".vpd",
        ".vdb",
        ".pyc",
        ".pyo",
        ".swp",
        ".bkp",
    }
)

DUPLICATE_COPY_RE = re.compile(r"\(\d+\)\.(sv|svh|v|py|json|xml|do)$", re.IGNORECASE)


@dataclass(frozen=True)
class HygieneViolation:
    """Single tracked file violating repository hygiene rules."""

    rel_path: str
    category: str
    reason: str


def default_repo_root() -> Path:
    """Resolve repository root relative to this script."""
    return Path(__file__).resolve().parents[2]


def list_tracked_files(repo_root: Path) -> list[str]:
    """Return POSIX-style relative paths of all git-tracked files."""
    proc = subprocess.run(
        ["git", "ls-files"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        check=True,
    )
    return [line.strip() for line in proc.stdout.splitlines() if line.strip()]


def classify_file(rel_path: str) -> HygieneViolation | None:
    """Return a HygieneViolation if `rel_path` should not be tracked in git."""
    norm = rel_path.replace("\\", "/")
    parts = norm.split("/")
    filename = parts[-1]
    suffix = Path(filename).suffix.lower()

    if norm.startswith("scripts/uvm_gen/generated/"):
        return HygieneViolation(
            rel_path=norm,
            category="Generated Scratch Output",
            reason="Generated example outputs belong locally, not in git.",
        )

    if filename.startswith("~$"):
        return HygieneViolation(
            rel_path=norm,
            category="Office Temp Lock File",
            reason="Temporary Microsoft Office lock file.",
        )

    if DUPLICATE_COPY_RE.search(filename):
        return HygieneViolation(
            rel_path=norm,
            category="Accidental Duplicate File",
            reason="OS-numbered copy filename (e.g. 'Module (5).sv').",
        )

    for segment in parts[:-1]:
        if segment in FORBIDDEN_DIR_NAMES:
            return HygieneViolation(
                rel_path=norm,
                category="Build / Cache Directory",
                reason=f"Tracked inside forbidden directory '{segment}/'.",
            )

    if "sim_runs" in parts[:-1]:
        sim_runs_idx = parts.index("sim_runs")
        subparts = parts[sim_runs_idx + 1 :]
        if len(subparts) != 1 or subparts[0] not in ALLOWED_SIM_RUN_FILES:
            return HygieneViolation(
                rel_path=norm,
                category="Heavy sim_runs Artifact",
                reason=(
                    "Only lightweight summaries "
                    f"({', '.join(sorted(ALLOWED_SIM_RUN_FILES))}) may be tracked "
                    "under sim_runs/."
                ),
            )

    if filename in FORBIDDEN_EXACT_NAMES:
        return HygieneViolation(
            rel_path=norm,
            category="Simulator / OS Artifact",
            reason=f"Forbidden generated artifact '{filename}'.",
        )

    if suffix in FORBIDDEN_EXTENSIONS:
        return HygieneViolation(
            rel_path=norm,
            category="Simulator / Cache File",
            reason=f"Forbidden generated extension '{suffix}'.",
        )

    return None


def find_violations(tracked_files: list[str]) -> list[HygieneViolation]:
    """Scan all tracked files and return all detected hygiene violations."""
    violations: list[HygieneViolation] = []
    for rel_path in tracked_files:
        violation = classify_file(rel_path)
        if violation is not None:
            violations.append(violation)
    return violations


def format_markdown_summary(
    total_tracked: int, violations: list[HygieneViolation]
) -> str:
    """Format a concise Markdown report suitable for GitHub Actions Job Summary."""
    lines = ["## Repository Hygiene Check", ""]
    if not violations:
        lines.append(
            f"All **{total_tracked}** tracked files passed repository hygiene checks."
        )
        return "\n".join(lines) + "\n"

    by_category: dict[str, list[HygieneViolation]] = {}
    for item in violations:
        by_category.setdefault(item.category, []).append(item)

    lines.append(
        f"Found **{len(violations)}** disallowed tracked file(s) "
        f"out of {total_tracked} tracked files."
    )
    lines.append("")
    lines.append("| Category | Count |")
    lines.append("| :--- | :---: |")
    for category, items in sorted(by_category.items()):
        lines.append(f"| {category} | {len(items)} |")

    lines.append("")
    lines.append("### Sample Offending Files (up to 25)")
    lines.append("")
    for item in violations[:25]:
        lines.append(f"- `{item.rel_path}` — {item.reason}")
    if len(violations) > 25:
        lines.append(f"- ... and {len(violations) - 25} more.")

    lines.append("")
    lines.append("### How to Fix Locally")
    lines.append("```bash")
    lines.append("git rm --cached <offending-file-or-folder>")
    lines.append("```")
    return "\n".join(lines) + "\n"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Verify no simulator/build/cache clutter is tracked in git."
    )
    parser.add_argument(
        "--repo-root",
        type=Path,
        default=default_repo_root(),
        help="Path to the git repository root (default: auto-detected).",
    )
    parser.add_argument(
        "--summary-file",
        type=Path,
        default=None,
        help="Optional Markdown output path (defaults to $GITHUB_STEP_SUMMARY if set).",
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

    repo_root = args.repo_root.resolve()
    tracked_files = list_tracked_files(repo_root)
    violations = find_violations(tracked_files)
    summary_md = format_markdown_summary(len(tracked_files), violations)

    summary_target = args.summary_file
    if summary_target is None and os.environ.get("GITHUB_STEP_SUMMARY"):
        summary_target = Path(os.environ["GITHUB_STEP_SUMMARY"])

    if summary_target is not None:
        summary_target.parent.mkdir(parents=True, exist_ok=True)
        with summary_target.open("a", encoding="utf-8") as handle:
            handle.write(summary_md + "\n")

    if violations:
        LOGGER.error(
            "Hygiene check failed with %d violation(s).", len(violations)
        )
        print(summary_md)
        return 1

    LOGGER.info(
        "Hygiene check passed (%d tracked files checked).", len(tracked_files)
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
