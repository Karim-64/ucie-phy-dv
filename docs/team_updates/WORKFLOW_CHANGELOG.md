# Team Workflow & Feature Changelog (`ucie-phy-dv`)

> **Purpose:** One living log for the whole team. Every time we add a new DV-Ops, tooling, or verification infrastructure feature, we log **what changed** and **how it affects your daily workflow** right here (newest entries on top).

---

## Quick Current-State Rules for Every Teammate

1. **Never manually delete QuestaSim files (`work/`, `cov_html/`, `design.bin`, `.wlf`, `.ucdb`, seed folders) before pushing** — `.gitignore` hides them automatically while keeping them on your laptop.
2. **Only 2 tiny result files stay tracked inside `sim_runs/`:** `summary.json` and `cov_report.txt`.
3. **Never use `git add -f`** on simulator folders, `__pycache__/`, or Office lock files (`~$*.xlsx`).
4. **Every PR runs 2 fast automatic CI checks (~20 sec):** `Repo Hygiene Guard` and `Python Automation & Smoke Tests`.

---

## Regression Coverage Upgrade — 3 Separate Detailed HTML Reports & Clean `cov_report.txt` *(2026-12-08)*

### What Changed
* **3 Separate Local HTML Coverage Reports (`python regress.py -j 4 --html-cov`):**
  * `sim_runs/cov_html_code/index.html` — Detailed **Code Coverage** (`-code bcesft -details`, scoped strictly to your DUT when `dut_module` or `dut_instance` is set).
  * `sim_runs/cov_html_cvg/index.html` — Detailed **Functional Coverage** (`-cvg -details -binrhs`, every covergroup/coverpoint/bin RHS).
  * `sim_runs/cov_html_assert/index.html` — Detailed **SVA Assertions & Cover Directives** (`-assert -directive -details`).
  * All `cov_html*/` folders stay **strictly local** (ignored by `.gitignore` and guarded by CI).
* **Clean, Zero-Noise `cov_report.txt` (~60–100 lines instead of 7,000+ lines):**
  * Replaced the noisy all-instance dump with 3 concise sections: **1. DUT Code Coverage Summary**, **2. Functional Coverage Summary**, and **3. SVA Assertions & Cover Directives**.
* **Parsed Coverage Metrics in `summary.json` + Auto-Wired `dut_module` in `uvm_gen`:**
  * `summary.json` now includes a structured `"coverage"` block (`code_pct`, `code_metrics`, `functional_pct`, `covergroup_types`, `assertions_total/passed/failed`).
  * `uvm_gen` now populates `"dut_module"` in generated `sim/regress_list.json` automatically when `<dut>` is declared.
  * Added `scripts/uvm_regression_runner/tests/test_regress.py` (executed automatically in GitHub Actions CI).

### How This Affects Your Daily Work
| Before | Now |
| :--- | :--- |
| Mixed `cov_html/` + no separate Code or Assertion HTML reports | `--html-cov` builds **3 dedicated local HTML reports** (`cov_html_code/`, `cov_html_cvg/`, `cov_html_assert/`). |
| 7,000+ lines of TB interface toggle noise in `cov_report.txt` | Clean ~65-line DUT + Covergroup + SVA summary readable directly on GitHub. |
| `summary.json` only had pass/fail test counts | `summary.json` now carries full parsed code/functional/SVA coverage numbers automatically. |

### Action Needed From Teammates
* Add `"dut_module": "<Your_DUT_Module_Name>"` (or `"dut_instance": "/tb_top/dut"` for `top_level` hierarchies) to your existing block's `regress_list.json`, or pass `--dut-module <NAME>` on the CLI.
* Copy the updated `scripts/uvm_regression_runner/regress.py` into existing block `sim/` folders (or run `python ../../../../scripts/uvm_regression_runner/regress.py -j 4 --html-cov`).

---

## Day 2 — `uvm_gen` Integration Upgrade: SVA Bind, Multi-Clock Domains, Direct RTL Paths & `pytest` *(2026-12-08)*

### What Changed
* **Standardized SVA Bind Module Generation (`sva/<name>_sva.sv`):**
  * Both single-agent and multi-agent modes now automatically generate `sva/<name>_sva.sv` (enabled by default via `<has_sva>true</has_sva>`, 100% backwards-compatible with existing XML specs).
  * Includes `default clocking`, auto-detected or explicit `<reset name="..." active_low="true|false"/>` for `default disable iff`, starter X-check/protocol assertion + cover skeletons, and a real IEEE 1800 `bind <DUT_MODULE> <name>_sva` in `tb/tb_top.sv` (vertical-reuse ready!).
  * Wired automatically into `sim/compile.f` and `sim/run.do` (including `coverage report -assert -summary`).
* **Multi-Clock Domain Support (`<clocks>`):**
  * Multi-agent specs now support `<clocks><clock name="wr_clk" period="10"/><clock name="rd_clk" period="4"/></clocks>` and per-agent `clock="..."` attributes — generating independent clock generators in `tb_top.sv`, clock-domain-aware interfaces, multi-clock DUT port mapping, and multi-clock `dump.do` wave groups.
* **Direct Shared Repo RTL Paths (`<rtl_dir>` + `<incdir>`):**
  * `<dut>` now accepts `<rtl_dir>../../../../rtl/sb/tx</rtl_dir>` and `<incdir>../../../../rtl/pkg</incdir>` so `compile.f` and `run.do` point **directly** to the shared `rtl/` tree (skipping local `RTL/` copies that drift out of sync!).
* **Cleaner `renderer.py` + `tb_top.sv` Fix + Integration Example + `pytest` Suite:**
  * Refactored `scripts/uvm_gen/uvm_gen/renderer.py`, fixed empty `#()` on parameterless single-agent `tb_top.sv`, added `scripts/uvm_gen/examples/dual_clk_integration_spec.xml`, and added `scripts/uvm_gen/tests/test_uvm_gen.py` (automatically executed in GitHub Actions CI on every PR).
  * Verified with real QuestaSim `vlog` + `vopt` (0 errors, 0 warnings) on both `pe_sbtx` (real `Priority_Encoder_SBTX.sv`) and dual-clock `cdc_bridge`.

### How This Affects Your Daily Work
| Before | Now |
| :--- | :--- |
| Hand-writing SVA files, `bind` statements, and `compile.f` / `run.do` edits on every block | Generated & wired automatically (`sva/<name>_sva.sv` + `bind` + `-assert` coverage report). |
| Hand-editing `tb_top.sv` and interfaces for dual-clock blocks (`SB_TX_TOP`, `MB_TX_TOP`, CDC FIFOs) | Declare `<clocks>` and `clock="..."` in XML (see `examples/dual_clk_integration_spec.xml`). |
| Copying RTL files into every block's local `RTL/` folder (creating stale copies when RTL is fixed) | Set `<rtl_dir>` under `<dut>` to compile directly against shared `rtl/`. |
| Risk of silently breaking `uvm_gen` when adding features | `scripts/uvm_gen/tests/test_uvm_gen.py` runs automatically in CI on every PR. |

### Action Needed From Teammates
* For any new `top_level` or IP testbench you generate, use `<rtl_dir>` pointing to `rtl/` and fill in your protocol assertions directly inside the generated `sva/<name>_sva.sv`.
* All existing XML specs continue to work unchanged (set `<has_sva>false</has_sva>` under `<env>` only if you want to omit `sva/`).

---

## Day 1 — Repo Hygiene, Smart `.gitignore` & GitHub Actions CI *(2026-12-08)*

### What Changed
* **Upgraded `.gitignore`:** Automatically ignores `work/`, `cov_html/`, `cov_html_cvg/`, `design.bin`, `qwave.db`, `modelsim.ini`, `*.wlf`, `*.ucdb`, `*.vstf`, per-seed folders inside `**/sim_runs/*`, `scripts/uvm_gen/generated/`, `__pycache__/`, `.pytest_cache/`, and `~$*` Office temp files — while explicitly keeping `sim_runs/summary.json`, `sim_runs/cov_report.txt`, and `sim_runs/summary.md`.
* **Cleaned Tracked Clutter:**
  * Untracked **698** heavy simulator/cache/generated files (`git rm --cached`, local files untouched).
  * Removed outdated duplicate `rtl/controller/Module_Partner (5).sv` (confirmed `Controller_TOP.sv` instantiates `Module_Partner.sv`).
* **Added GitHub Actions CI (`.github/workflows/ci.yml`):**
  * `scripts/ci/check_repo_hygiene.py` — **Blocking** guard preventing accidental commits of simulator outputs, `*.bkp`, `__pycache__/`, `~$*`, or duplicate `(N).sv` files.
  * `python-tests` — **Blocking** syntax check, `uvm_gen`/`regress.py` `--dry-run` smoke tests, and `pytest scripts -v` (starting with `scripts/ci/tests/test_ci_scripts.py`).
* **Added `CONTRIBUTING.md`:** One-page reference at repo root for branch naming, Questa/Git routine, CI checks, coverage exclusions, and RTL bug filing.

### How This Affects Your Daily Work
| Before | Now |
| :--- | :--- |
| Manually deleting `work/`, `cov_html/`, `design.bin`, seed folders before `git add .` | **Stop deleting them manually.** Leave them on your laptop — `.gitignore` hides all heavy outputs automatically. |
| Committing 120+ Questa HTML/JS/CSS files per block | `git add .` stages **only** your source code + tiny `sim_runs/summary.json` & `sim_runs/cov_report.txt` (which feed our upcoming Day 3/4 live dashboard). |
| Accidentally pushing `vsim_stacktrace.vstf`, `*.bkp`, `__pycache__/`, or `~$*.xlsx` | Blocked automatically by `.gitignore` + CI Hygiene Guard. |
| Editing Python scripts without knowing if old behavior broke | CI runs `py_compile`, `--dry-run` smoke tests, and `pytest` automatically on every PR. |

### Action Needed From Teammates
1. **Run `git pull` on `main`:** Git will remove old tracked copies of `cov_html/`, `design.bin`, `modelsim.ini`, `__pycache__/`, and `scripts/uvm_gen/generated/` from your working tree. This is **100% safe** — zero RTL, TB, `summary.json`, or `cov_report.txt` files are touched. Re-running `python regress.py --html-cov` regenerates local HTML coverage anytime.
2. **Use this 3-step routine after verifying any block:**
   ```bash
   python regress.py -j 4 --html-cov   # inspect sim_runs/cov_html/index.html locally
   git status                          # only source files + summary.json + cov_report.txt appear
   git add . && git commit -m "..." && git push
   ```

---

<!-- Future entries (Day 2, Day 3, ...) will be inserted directly above Day 1 so newest updates always appear first. -->
