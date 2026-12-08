# UCIe 3.0 PHY Verification — Project Excellence Roadmap

> **Core Principle:** Zero wasted effort. Every item below **directly helps the team** (saves hours, catches real RTL bugs, or builds graduation-thesis content automatically) while elevating `ucie-phy-dv` into an industry-grade silicon verification portfolio.
>
> **Execution Order:** 4 focused phases — **DV-Ops & Tooling (Days 1–4) → Sign-Off Rigor (Days 5–6) → Technical Depth (Days 7–10) → Storytelling & Showcase (Days 11–12)**.
> **Cadence:** Work through **1 focused item per day** (1 clean PR per item), and log every completed feature + workflow impact in `docs/team_updates/WORKFLOW_CHANGELOG.md`.

---

## Master Progress Tracker

| Day | Phase | Initiative | Thesis Ch. | Owner | Status | PR / Link |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: |
| **Day 1** | DV-Ops & Tooling | Repo Hygiene & Fast GitHub Actions CI | Ch. 4 | _Team_ | `[x]` Done (ready to push) | `.github/workflows/ci.yml` |
| **Day 2** | DV-Ops & Tooling | `uvm_gen` Upgrade (`SVA` Bind + Multi-Clock + `<rtl_dir>` + `pytest`) | Ch. 4 | _Team_ | `[x]` Done | `scripts/uvm_gen/` |
| **Day 3** | DV-Ops & Tooling | Unified Multi-Block Regression Aggregator (`regress_all.py`) | Ch. 4 | _TBD_ | `[ ]` Pending | — |
| **Day 4** | DV-Ops & Tooling | Interactive HTML Sign-Off Dashboard + GitHub Pages | Ch. 4, 8 | _TBD_ | `[ ]` Pending | — |
| **Day 5** | Sign-Off Rigor | UCIe 3.0 Spec-to-Verification Traceability Matrix (`vPlan`) | Ch. 3, App. | _TBD_ | `[ ]` Pending | — |
| **Day 6** | Sign-Off Rigor | Coverage Exclusion Justification Log | Ch. 5, App. | _TBD_ | `[ ]` Pending | — |
| **Day 7** | Technical Depth | Automated RTL Mutation / Fault-Injection Audit | Ch. 7 | _TBD_ | `[ ]` Pending | — |
| **Day 8** | Technical Depth | Targeted Formal Property Verification (FPV) on CDC & FSM | Ch. 7 | _TBD_ | `[ ]` Pending | — |
| **Day 9** | Technical Depth | Vertical Reuse & Die-to-Die Back-to-Back Link Architecture | Ch. 3, 6 | _TBD_ | `[ ]` Pending | — |
| **Day 10** | Technical Depth | UCIe 3.0 Negative & Chaos Stress Test Suite | Ch. 6 | _TBD_ | `[ ]` Pending | — |
| **Day 11** | Storytelling | Curated RTL Bug Hall of Fame & Architecture Decision Records | Ch. 3, 7 | _TBD_ | `[ ]` Pending | — |
| **Day 12** | Showcase | Flagship `README.md`, Architecture Diagrams & 90s Demo | Ch. 8 / Defense | _TBD_ | `[ ]` Pending | — |

---

## Horizontal Team Ownership Model

Alongside each teammate's assigned PHY blocks (`SB_TX`, `SB_RX`, `MB_TX`, `MB_RX`), assign **one horizontal pillar per teammate** so workload stays balanced and everyone gets a distinct senior-level bullet on their CV:

* **Track A — Tooling & CI Lead:** Days 1, 2 (`GitHub Actions CI & Hygiene`, `uvm_gen` Upgrade & `pytest`)
* **Track B — Regression & Dashboard Lead:** Days 3, 4 (`regress_all.py`, Interactive HTML Sign-Off Dashboard + GitHub Pages)
* **Track C — Sign-Off & Integration Lead:** Days 5, 6, 9, 11 (`vPlan`, `Coverage Exclusions`, `Vertical Reuse / B2B`, `Bug Hall of Fame & ADRs`)
* **Track D — Verification Depth & Showcase Lead:** Days 7, 8, 10, 12 (`Mutation Audit`, `Formal FPV`, `Negative/Chaos Stress`, `Flagship README & Demo`)

---

## Phase 1 — DV-Ops & Tooling *(Days 1–4)*

### Day 1 — Repo Hygiene & Fast GitHub Actions CI
- **Status:** `[x]` Done (ready to commit & push)
- **Goal:** Clean tracked build artifacts from git and add a fast (~20 sec) PR CI gate requiring **zero commercial simulator licenses**.
- **Why it helps the team:** Permanently stops `__pycache__/`, `sim_runs/`, `work/`, `.wlf`, `.ucdb`, and `*.bkp` clutter on `main`, and verifies all Python automation tools on every PR.
- **Deliverables:**
  - Updated `.gitignore` covering `sim_runs/`, `__pycache__/`, `*.pyc`, `.pytest_cache/`, `cov_html*/`, `modelsim.ini`, `work/`, `*.wlf`, `*.ucdb`, `*.bkp`, `transcript`.
  - Clean currently tracked clutter (`__pycache__/*.pyc`, `verification/**/sim_runs/`, `*.drawio.bkp`, and `rtl/controller/Module_Partner (5).sv`).
  - `.github/workflows/ci.yml` running:
    1. **Repo hygiene guard** (fails if forbidden simulator/cache artifacts or duplicate `(N).sv` files are committed).
    2. **`pytest` & dry-run smoke tests** for `scripts/`.
  - `CONTRIBUTING.md` documenting branch naming, PR checklist, coverage exclusion rule, and RTL bug filing.
- **Definition of Done:**
  - [x] CI workflow passes local checks (`check_repo_hygiene.py`, dry-runs, unit tests) and triggers on PRs to `main`.
  - [x] Zero tracked `__pycache__/`, `sim_runs/` heavy dumps, or duplicate `(N).sv` artifacts remain in git.
  - [x] `CONTRIBUTING.md` and living team workflow log (`docs/team_updates/WORKFLOW_CHANGELOG.md`) created.

---

### Day 2 — `uvm_gen` Upgrade (`SVA` Bind + Multi-Clock + `<rtl_dir>` + `pytest`)
- **Status:** `[x]` Done
- **Goal:** Add vertical-reuse SVA bind-module generation, multi-clock domain support, direct shared repo `<rtl_dir>` paths, clean `renderer.py` architecture, and a full `pytest` suite to `scripts/uvm_gen`.
- **Why it helps the team:** Every upcoming `top_level` (including dual-clock `SB_TX_TOP`/`MB_TX_TOP`/CDC) and IP environment generates SVA-bound, regression-ready, directly-wired-to-`rtl/` scaffolds in seconds with zero manual drift.
- **Deliverables:**
  - `scripts/uvm_gen/templates/sva/sva.sv.j2` bind-module template wired into both single-agent & multi-agent `renderer.py`, `tb_top.sv.j2`, `compile.f.j2`, and `run.do.j2`.
  - Multi-clock `<clocks>` + per-agent `@clock` support + `<rtl_dir>` / `<incdir>` support + `examples/dual_clk_integration_spec.xml`.
  - `scripts/uvm_gen/tests/test_uvm_gen.py` `pytest` suite covering all examples, SVA bind, multi-clock, `<rtl_dir>`, and fail-fast validation (executed automatically by CI).
- **Definition of Done:**
  - [x] `test_uvm_gen.py` passes locally and runs automatically in GitHub Actions CI (`pytest scripts -v`).
  - [x] Generated `pe_sbtx` and dual-clock `cdc_bridge` environments compile and elaborate cleanly with QuestaSim `vlog` + `vopt` (0 errors) and pass `regress.py --dry-run`.

---

### Day 3 — Unified Multi-Block Regression Aggregator (`regress_all.py`)
- **Status:** `[ ]`
- **Goal:** Add machine-readable JSON reporting to `regress.py` and build a top-level `regress_all.py` orchestrator across all `SB_TX`, `SB_RX`, `MB_TX`, `MB_RX`, and `top_level` blocks.
- **Why it helps the team:** One command validates the entire repository before major merges or advisor reviews and flags exact pass/fail or coverage regressions per block.
- **Deliverables:**
  - Per-block `summary.json` emitted automatically by `scripts/uvm_regression_runner/regress.py` (block name, tests run, pass/fail counts, seeds, elapsed time, failure buckets, and parsed `vcover` code/functional/assertion coverage %).
  - `scripts/uvm_regression_runner/regress_all.py` + `regress_manifest.json` supporting `--dry-run`, `--subsystem SB_TX`, `--collect-only` (aggregate existing `summary.json` files without re-simulating), and emitting `docs/reports/regression_summary.json` + Markdown table.
  - `scripts/uvm_regression_runner/tests/` `pytest` suite testing log parsing, signature bucketing, `vcover` report parsing, and multi-block aggregation.
- **Definition of Done:**
  - [ ] `pytest scripts/uvm_regression_runner/tests` passes in CI.
  - [ ] `regress_all.py --dry-run` validates every registered block in `regress_manifest.json`.
  - [ ] Running on >=2 blocks produces `regression_summary.json` and a clean Markdown status table.

---

### Day 4 — Interactive HTML Sign-Off Dashboard + GitHub Pages
- **Status:** `[ ]`
- **Goal:** Build a zero-dependency static HTML sign-off dashboard generated straight from `regression_summary.json` (with hooks ready for Day 5 `vPlan` and GitHub bug counts) and host it on GitHub Pages.
- **Why it helps the team:** Gives the entire team a live visual command center for coverage closure and acts as a live interactive demo during your graduation defense.
- **Deliverables:**
  - `scripts/uvm_regression_runner/build_dashboard.py` rendering `docs/dashboard/index.html` (self-contained HTML/CSS/JS, dark/light clean engineering UI).
  - Dashboard widgets:
    - Top KPI strip (Total Blocks, Passing %, Avg Code Cov, Avg Func Cov, Avg SVA Cov, Total Seeds, Open Bugs).
    - Subsystem breakdown (`SB_TX`, `SB_RX`, `MB_TX`, `MB_RX`, `PHY_TOP`) with visual progress bars.
    - Searchable/filterable block-by-block table with status badges and links to block docs/issues.
  - `.github/workflows/pages.yml` publishing `docs/dashboard/` automatically to GitHub Pages on push to `main`.
- **Definition of Done:**
  - [ ] `build_dashboard.py` generates `docs/dashboard/index.html` cleanly from `regression_summary.json` (with sample/real data).
  - [ ] Live GitHub Pages URL loads cleanly on desktop and mobile.

---

## Phase 2 — Sign-Off Rigor *(Days 5–6)*

### Day 5 — UCIe 3.0 Spec-to-Verification Traceability Matrix (`vPlan`)
- **Status:** `[ ]`
- **Goal:** Create a structured Verification Plan linking UCIe 3.0 spec requirements directly to tests, covergroups, SVA assertions, and coverage status.
- **Deliverables:**
  - `docs/vplan/ucie_phy_vplan.csv` (`Req_ID | UCIe_Spec_Section | Subsystem | Block | Feature_Description | Verification_Method | Test_or_CG_or_Assert | Priority | Status | Coverage_% | Owner`).
  - Auto-rendered `docs/vplan/README.md` + integration into the Day 4 HTML Dashboard.
- **Definition of Done:**
  - [ ] Schema agreed by team, populated for `SB_TX` + structured sections for `SB_RX`, `MB_TX`, `MB_RX`, `PHY_TOP`.

---

### Day 6 — Coverage Exclusion Justification Log
- **Status:** `[ ]`
- **Goal:** Document every code/functional coverage exclusion across closed blocks with clear technical justification.
- **Deliverables:**
  - `docs/coverage_exclusions.md` (`Block | File & Line/Bin | Exclusion Type | Technical Justification | Reviewer | Approved`) backfilled for already-closed blocks (e.g., `fifo_sbtx`).
- **Definition of Done:**
  - [ ] Every existing exclusion `.do` file has a documented rationale entry and PR review rule in `CONTRIBUTING.md`.

---

## Phase 3 — Technical Depth *(Days 7–10)*

### Day 7 — Automated RTL Mutation / Fault-Injection Audit
- **Status:** `[ ]`
- **Goal:** Inject 15–20 realistic synthetic RTL faults into verified blocks on temporary copies and measure your testbench's bug-detection rate (SVA vs. UVM Scoreboard).
- **Deliverables:**
  - `scripts/mutation_audit/mutate.py` + `mutations.json`.
  - Pilot audit report `docs/reports/mutation_audit_report.md` on 2–3 critical blocks (`Credits_Handler_SBTX`, `fsm_sbtx`, `async_fifo_sbtx`).
- **Definition of Done:**
  - [ ] >=15 realistic faults evaluated safely without modifying repo RTL; kill rate and detector breakdown documented.

---

### Day 8 — Targeted Formal Property Verification (FPV) on CDC & FSM
- **Status:** `[ ]`
- **Goal:** Prove existing SVA + CDC integrity / FSM deadlock-freedom formally on `async_fifo_sbtx` and `fsm_sbtx` (Questa PropCheck or open-source SymbiYosys).
- **Deliverables:**
  - `verification/formal/` configs + formal `assert`/`assume`/`cover` suites.
  - `docs/reports/formal_verification_report.md` summarizing proven properties and dynamic vs. formal findings.
- **Definition of Done:**
  - [ ] >=2 critical blocks run reproducibly with documented proof results.

---

### Day 9 — Vertical Reuse & Die-to-Die Back-to-Back Link Architecture
- **Status:** `[ ]`
- **Goal:** Document and diagram active-to-passive UVC vertical reuse, virtual sequencer layering, and Die-to-Die Back-to-Back (`SB_TX ↔ SB_RX`, `MB_TX ↔ MB_RX` → `Die A PHY ↔ Die B PHY`) verification architecture.
- **Deliverables:**
  - `docs/architecture/vertical_reuse_and_b2b.md` + Draw.io diagram (`docs/assets/diagrams/vertical_reuse_b2b.drawio` + SVG/PNG).
- **Definition of Done:**
  - [ ] Reviewed across all subsystem owners; ready integration checklist for `top_level` and B2B loopback.

---

### Day 10 — UCIe 3.0 Negative & Chaos Stress Test Suite
- **Status:** `[ ]`
- **Goal:** Build reusable negative-testing sequences (mid-transfer async reset, credit starvation/overflow, corrupted sideband packets, `Timer_ms_SBTX` timeout recovery, CDC clock jitter).
- **Deliverables:**
  - Reusable stress/error-injection sequences + dedicated `regress_list.json` entries linked to `vPlan`.
- **Definition of Done:**
  - [ ] >=4 distinct negative/chaos scenarios implemented and verified (or filing real RTL bugs!).

---

## Phase 4 — Storytelling & Showcase *(Days 11–12)*

### Day 11 — Curated RTL Bug Hall of Fame & Architecture Decision Records
- **Status:** `[ ]`
- **Goal:** Profile the top 6–10 real RTL bugs caught across the team (with annotated waveforms and PR fix links) plus 3–5 concise ADRs explaining key DV design trade-offs.
- **Deliverables:**
  - `docs/bug_hall_of_fame.md` + waveforms in `docs/assets/bugs/`.
  - `docs/architecture_decisions.md` (TLM-FIFO scoreboards, CDC strategy, XML+Jinja2 `uvm_gen`, active/passive reuse).
- **Definition of Done:**
  - [ ] >=5 real bugs documented with waveforms & PR links; >=3 ADRs reviewed.

---

### Day 12 — Flagship `README.md`, Architecture Diagrams & 90s Demo
- **Status:** `[ ]`
- **Goal:** Upgrade root `README.md` into a visual, recruiter- and jury-ready storefront tying together Days 1–11.
- **Deliverables:**
  - Exported Draw.io diagrams (`docs/assets/diagrams/`), badges, Key Metrics Banner, live Dashboard link, accurate layout, auto-updated Block Matrix, and 60–90s demo GIF/clip.
- **Definition of Done:**
  - [ ] All links, badges, and diagrams render cleanly on GitHub.

---

## Suggested 8-Chapter Thesis Mapping

| Chapter | Title | Pulls Directly From |
| :---: | :--- | :--- |
| **Ch. 1** | Introduction & UCIe 3.0 Standard Overview | UCIe 3.0 spec (upgrades over 2.0) |
| **Ch. 2** | UCIe 3.0 Logical PHY Architecture & Subsystem Specs | Existing Black-Box Specs (`SB_TX_Top_BlackBox_Spec`, etc.) |
| **Ch. 3** | Verification Methodology, Traceability (`vPlan`) & Trade-Offs | **Days 5, 9, 11** (`vPlan`, `Vertical Reuse`, `ADRs`) |
| **Ch. 4** | Automated Verification Infrastructure & DV-Ops Pipeline | **Days 1, 2, 3, 4** (`CI/Hygiene`, `uvm_gen`, `regress_all`, `Dashboard`) |
| **Ch. 5** | IP-Level & Subsystem (`top_level`) Verification | IP/Top TBs + **Day 6** (`Coverage Exclusions`) |
| **Ch. 6** | Die-to-Die Back-to-Back Integration & Chaos Stress Testing | **Days 9, 10** (`SB_TX↔SB_RX`, `MB_TX↔MB_RX`, Full PHY, Negative Suite) |
| **Ch. 7** | Verification Quality Evaluation: Mutation Audit, Formal (FPV) & Bug Analysis | **Days 7, 8, 11** (`Mutation`, `Formal FPV`, `Bug Hall of Fame`) |
| **Ch. 8** | Sign-Off Summary, Conclusion & Future Work + **Appendices** | Live Metrics Scratchpad + Full `vPlan`, Exclusions & Bug Tables |

---

## Live CV & Thesis Metrics Scratchpad *(Update as You Go)*

* **Total UCIe 3.0 PHY Sub-IPs / Subsystems Verified:** `_TBD_`
* **Total Unique RTL Bugs Filed & Resolved:** `_TBD_` *(SVA: `X`, Scoreboard: `Y`, Formal: `Z`, B2B: `W`)*
* **Code / Functional / Assertion Coverage Closure:** `_TBD_%` *(with documented exclusions)*
* **Mutation / Fault-Injection Detection Rate:** `_TBD_%` (`_X_ / _Y_` injected RTL faults caught)
* **Formal Properties Proven:** `_TBD_` across `_N_` CDC/FSM blocks
* **Total Regression Tests / Randomized Seeds Executed:** `_TBD_`
* **`uvm_gen` Productivity Gain:** Reduced new UVM testbench bring-up from `~_X_ hrs` to `~_Y_ mins` across `_N_` blocks
