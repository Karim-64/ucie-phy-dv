# Team Update — New Git Hygiene & Automated CI Workflow

Hey team — we just upgraded the repository's `.gitignore` and added automated **GitHub Actions CI** as part of our project engineering upgrade.

> **TL;DR:** **Stop manually deleting QuestaSim files (`work/`, `cov_html/`, `design.bin`, `.wlf`, `.ucdb`, seed folders) before pushing!** Git now ignores all of them automatically while keeping your local copies safe on your laptop.

---

## 1. What Changed Today

1. **Upgraded `.gitignore` + Cleaned ~700 Tracked Clutter Files**
   * Automatically ignores: `work/`, `cov_html/`, `cov_html_cvg/`, `design.bin`, `qwave.db`, `modelsim.ini`, `*.wlf`, `*.ucdb`, `*.vstf`, per-seed run folders inside `sim_runs/`, `__pycache__/`, `scripts/uvm_gen/generated/`, and Office temp lock files (`~$*.xlsx`).
   * **What *does* stay tracked inside `sim_runs/`:** only the **2 tiny text files** (~5 KB total):
     * `sim_runs/summary.json` (pass/fail + all seeds)
     * `sim_runs/cov_report.txt` (readable coverage summary)
   * These two tiny files will automatically feed our upcoming **Unified Regression Aggregator** and **Live HTML Sign-Off Dashboard**!
   * Removed the outdated duplicate `rtl/controller/Module_Partner (5).sv` (confirmed `Controller_TOP.sv` uses `Module_Partner.sv`).

2. **Added Automated GitHub Actions CI (`.github/workflows/ci.yml`)**
   Runs automatically on every PR in `<2 min` (no Questa license required):
   * **Repo Hygiene Guard *(Blocking)*:** Catches accidental commits of simulator outputs, `__pycache__/`, `~$*` lock files, or duplicate `(N).sv` files.
   * **RTL Lint Summary *(Non-Blocking DV Radar)*:** Runs Verilator `--lint-only -Wall` across `rtl/` and posts a clean warning summary (`LATCH`, `UNDRIVEN`, `WIDTH`, etc.) in the **Actions → Job Summary** tab. It **never blocks your PR** — use it as free extra bug detection!
   * **Python Automation Tests *(Blocking)*:** Checks `uvm_gen`, `regress.py`, and `pytest` tests so script edits never break anyone's workflow.

3. **Added `CONTRIBUTING.md`**
   One-page team reference at the repo root covering branch naming, Questa/Git workflow, CI checks, and PR rules.

---

## 2. How Your Daily Workflow Changes

| Before | Now |
| :--- | :--- |
| Manually delete `work/`, `cov_html/`, `design.bin`, seed folders before `git add .` | **Leave everything on your laptop!** `.gitignore` hides all heavy Questa files automatically. |
| Pushing 120+ Questa HTML/JS files per block | `git add .` stages **only** your source code + `sim_runs/summary.json` + `sim_runs/cov_report.txt`. |
| Accidentally committing `vsim_stacktrace.vstf`, `__pycache__/`, or `~$*.xlsx` | Blocked automatically by `.gitignore` + CI Hygiene Guard. |
| Only finding width/latch RTL bugs late in simulation | Every PR gives a free Verilator **RTL Lint Summary** in the GitHub Actions tab. |

### Your New 3-Step Routine After Running Questa
```bash
# 1. Run regression & inspect cov_html locally as usual
python regress.py -j 4 --html-cov

# 2. Check git status — only source files + summary.json + cov_report.txt show up!
git status

# 3. Commit & push normally (never use `git add -f` on ignored files)
git add .
git commit -m "verify <block>: 100% cov + SVA"
git push
```

---

## 3. One-Time Heads-Up When You `git pull` Next

When you pull this update into your local repo:
* Git will automatically remove the old tracked copies of `cov_html/`, `design.bin`, `modelsim.ini`, `__pycache__/`, and `scripts/uvm_gen/generated/` from your working tree.
* **This is completely normal and safe** — zero RTL, testbench, `summary.json`, or `cov_report.txt` files are deleted.
* Whenever you want local `cov_html/` again for any block, just re-run `python regress.py --html-cov` (it stays on your disk and won't show up in `git status`).
* If you have an open local branch with uncommitted Questa junk, just pull `main` after committing your source changes (or run `git rm -r --cached <folder>` if CI flags an old file on your branch).

---

*Full workflow reference: see `CONTRIBUTING.md` at the root of the repo.*
