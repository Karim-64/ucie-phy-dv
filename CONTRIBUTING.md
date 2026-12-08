# Contributing to `ucie-phy-dv`

This guide defines the team's daily Git, QuestaSim, CI, and RTL bug-tracking workflow so every teammate can move fast without fighting merge conflicts or simulator clutter.

---

## 1. Branch Naming & Pull Requests

Always work on a feature branch — never push directly to `main`:

```text
<INITIALS>/<level>/<subsystem>/<block_or_topic>
```

Examples:
* `KMA/ip-level/sb-tx/FSM_SBTX`
* `MBN/top-level/sb-tx/SB_TX_TOP`
* `SN/ip-verif/sb-rx/Pattern_detector_SBRX`

Open a Pull Request into `main` when your regression passes and all required CI checks are green.

---

## 2. Running QuestaSim & What Gets Committed

**Do NOT manually delete Questa files anymore.** `.gitignore` automatically hides all heavy simulator and cache outputs (`work/`, `cov_html/`, `cov_html_cvg/`, `design.bin`, `qwave.db`, `modelsim.ini`, `*.wlf`, `*.ucdb`, `*.vstf`, per-seed run folders, `__pycache__/`, and `scripts/uvm_gen/generated/`).

### Normal Verification Routine
1. Run your regression locally:
   ```bash
   python regress.py -j 4 --html-cov
   ```
2. Open `sim_runs/cov_html/index.html` locally in your browser to inspect coverage and debug waveforms as usual.
3. Run `git status` and commit normally:
   * Only your **source files** (RTL/TB/SVA/docs) and the **2 tiny summary files** inside `sim_runs/` will appear:
     * `sim_runs/summary.json` (pass/fail, seeds, runtimes)
     * `sim_runs/cov_report.txt` (human-readable `vcover` report)
   * Every heavy Questa file stays safely on your disk and is automatically ignored by git.

> **Never use `git add -f`** on ignored simulator folders or `~$*.xlsx` lock files — CI will reject the PR.

---

## 3. Automated GitHub Actions CI Checks

Every Pull Request automatically runs `.github/workflows/ci.yml` (runs in `<2 min`, no Questa license needed):

| Check | Blocking? | What It Does |
| :--- | :---: | :--- |
| **Repo Hygiene Guard** (`hygiene-check`) | **Yes** | Blocks PRs that accidentally commit `work/`, `cov_html/`, `design.bin`, `.wlf`, `.ucdb`, `__pycache__/`, `~$*` lock files, or duplicate `(N).sv` files. |
| **RTL Lint Summary** (`rtl-lint`) | **No** *(Info only)* | Runs Verilator `--lint-only -Wall` across `rtl/` and posts a clean DV warning summary (`LATCH`, `UNDRIVEN`, `WIDTH`, etc.) in the Actions Job Summary. |
| **Python Automation & Smoke Tests** (`python-tests`) | **Yes** | Compiles all Python scripts, runs `--dry-run` checks on `uvm_gen` & `regress.py`, and executes `pytest scripts`. |

You can also run the hygiene check locally anytime:
```bash
python scripts/ci/check_repo_hygiene.py
```

---

## 4. Verification Quality & Sign-Off Rules

* **RTL Bugs:** Whenever your testbench or lint radar catches an RTL bug, file it using the **RTL Bug** GitHub Issue template (`.github/ISSUE_TEMPLATE/rtl_bug.yml`) and link the issue in the fix PR.
* **Coverage Exclusions:** Every waived line/branch/expression in a `.do` exclusion file must include a clear technical justification (why it is unreachable/waived) for sign-off review.
* **Tooling Edits (`scripts/`):** When changing `uvm_gen`, `regress.py`, or CI scripts, run `pytest scripts -v` before opening your PR.

---

## 5. Pull Request Checklist

- [ ] Regression passes locally (`regress.py --cov`) with updated `sim_runs/summary.json` & `sim_runs/cov_report.txt`.
- [ ] No simulator artifacts, `__pycache__/`, or duplicate files staged.
- [ ] Any RTL bug caught is logged as a GitHub Issue and referenced in the PR.
- [ ] Any coverage exclusion has a clear rationale.
- [ ] All blocking GitHub Actions CI checks are green.
