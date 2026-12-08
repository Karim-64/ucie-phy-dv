# Team Workflow & Feature Changelog (`ucie-phy-dv`)

> **Purpose:** One living log for the whole team. Every time we add a new DV-Ops, tooling, or verification infrastructure feature, we log **what changed** and **how it affects your daily workflow** right here (newest entries on top).

---

## Quick Current-State Rules for Every Teammate

1. **Never manually delete QuestaSim files (`work/`, `cov_html/`, `design.bin`, `.wlf`, `.ucdb`, seed folders) before pushing** — `.gitignore` hides them automatically while keeping them on your laptop.
2. **Only 2 tiny result files stay tracked inside `sim_runs/`:** `summary.json` and `cov_report.txt`.
3. **Never use `git add -f`** on simulator folders, `__pycache__/`, or Office lock files (`~$*.xlsx`).
4. **Every PR runs 3 automatic CI checks** (`Repo Hygiene Guard` & `Python Automation Tests` are blocking; `RTL Lint Summary` is **non-blocking** informational radar).

---

## Day 1 — Repo Hygiene, Smart `.gitignore` & GitHub Actions CI *(2026-12-08)*

### What Changed
* **Upgraded `.gitignore`:** Automatically ignores `work/`, `cov_html/`, `cov_html_cvg/`, `design.bin`, `qwave.db`, `modelsim.ini`, `*.wlf`, `*.ucdb`, `*.vstf`, per-seed folders inside `**/sim_runs/*`, `scripts/uvm_gen/generated/`, `__pycache__/`, `.pytest_cache/`, and `~$*` Office temp files — while explicitly keeping `sim_runs/summary.json`, `sim_runs/cov_report.txt`, and `sim_runs/summary.md`.
* **Cleaned Tracked Clutter:**
  * Untracked **698** heavy simulator/cache/generated files (`git rm --cached`, local files untouched).
  * Removed outdated duplicate `rtl/controller/Module_Partner (5).sv` (confirmed `Controller_TOP.sv` instantiates `Module_Partner.sv`).
* **Added GitHub Actions CI (`.github/workflows/ci.yml`):**
  * `scripts/ci/check_repo_hygiene.py` — **Blocking** guard preventing accidental commits of simulator outputs, `__pycache__/`, `~$*`, or duplicate `(N).sv` files.
  * `scripts/ci/run_rtl_lint.py` — **Non-blocking** Verilator `--lint-only -Wall` radar across `SB_TX`, `SB_RX`, `MB_TX`, `MB_RX`, and `Controller`, posting a clean warning summary (`LATCH`, `UNDRIVEN`, `WIDTH`, etc.) to the GitHub Actions Job Summary.
  * `python-tests` — **Blocking** syntax check, `uvm_gen`/`regress.py` `--dry-run` smoke tests, and `pytest scripts -v` (starting with `scripts/ci/tests/test_ci_scripts.py`).
* **Added `CONTRIBUTING.md`:** One-page reference at repo root for branch naming, Questa/Git routine, CI checks, coverage exclusions, and RTL bug filing.

### How This Affects Your Daily Work
| Before | Now |
| :--- | :--- |
| Manually deleting `work/`, `cov_html/`, `design.bin`, seed folders before `git add .` | **Stop deleting them manually.** Leave them on your laptop — `.gitignore` hides all heavy outputs automatically. |
| Committing 120+ Questa HTML/JS/CSS files per block | `git add .` stages **only** your source code + tiny `sim_runs/summary.json` & `sim_runs/cov_report.txt` (which feed our upcoming Day 3/4 live dashboard). |
| Accidentally pushing `vsim_stacktrace.vstf`, `__pycache__/`, or `~$*.xlsx` | Blocked automatically by `.gitignore` + CI Hygiene Guard. |
| Discovering latches or undriven RTL signals late in simulation | Every PR gives a free Verilator **RTL Lint Summary** in **Actions → Job Summary** (never blocks your PR). |
| Editing Python scripts without knowing if old behavior broke | CI runs `py_compile`, `--dry-run` smoke tests, and `pytest` automatically on every PR. |

### Action Needed From Teammates
1. **Run `git pull` on `main`:** Git will remove old tracked copies of `cov_html/`, `design.bin`, `modelsim.ini`, `__pycache__/`, and `scripts/uvm_gen/generated/` from your working tree. This is **100% safe** — zero RTL, TB, `summary.json`, or `cov_report.txt` files are touched. Re-running `python regress.py --html-cov` regenerates local HTML coverage anytime.
2. **Use this 3-step routine after verifying any block:**
   ```bash
   python regress.py -j 4 --html-cov   # inspect sim_runs/cov_html/index.html locally
   git status                          # only source files + summary.json + cov_report.txt appear
   git add . && git commit -m "..." && git push
   ```
3. **Peek at the Actions tab on your PR** to spot any high-signal `LATCH` or `UNDRIVEN` lint alerts in your subsystem.

---

<!-- Future entries (Day 2, Day 3, ...) will be inserted directly above Day 1 so newest updates always appear first. -->
