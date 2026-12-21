# SB_TX_Top — Verification Execution Plan & Milestones

**DUT:** `SB_TX_Top` ([rtl/sb/tx/SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv) + 23 RTL submodules)  
**Specification Baseline:** UCIe Specification Rev 3.0 (Ch. 4, 7, 10) & UCIe 2.0 Thesis Baseline — UCIe-S x16 Standard Package, Non-PMO (64+32 UI), 32-bit RDI Cfg (`NC=32`), dual clock domains (`LCLK` / `SBCLK`)  
**Last Updated:** 2026-12-21  
**Tracker Source of Truth:** [SB_TX_Top_tasks.csv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_tasks.csv)

---

## 1. Related Authoritative Documents
- **UVM Architecture:** [SB_TX_Top_UVM_Architecture.drawio](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Architecture.drawio)
- **Scoreboard Architecture:** [SB_TX_Top_Scoreboard_Architecture.svg](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Scoreboard_Architecture.svg)
- **Agent & Signal Ownership:** [SB_TX_Top_UVM_Agents_Mapping.xlsx](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Agents_Mapping.xlsx)
- **Constraints & Debug Guide (`C1`–`C12`):** [SB_TX_Top_UVM_Constraints_and_Debug_Guide.md](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Constraints_and_Debug_Guide.md)
- **Functional Requirements & SVAs:** [SB_TX_Top_Functional_Requirements.xlsx](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Functional_Requirements.xlsx)
- **Feature VPlan (`CAT-01`–`CAT-10`, `F01`–`F30`):** [SB_TX_Top_Verification_Features.xlsx](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Verification_Features.xlsx)
- **Detailed Flow VPlan:** [SB_TX_Top_Verification_Plan.xlsx](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Verification_Plan.xlsx) *(Note: `FLOW-01` populated; `FLOW-02`–`FLOW-09` pending detail if needed)*
- **RTL Integration Edits Log:** [SB_TX_Top_Functional_Edits.md](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Functional_Edits.md)

---

## 2. Current Baseline (Phase 0 Complete)
- **RTL Integration:** Full `SB_TX_Top` compilation (`vlog`) and elaboration (`vopt`) across all 24 `rtl/sb/tx/` files + `Universal_pkg.sv` passes with **0 Errors, 0 Warnings**.
- **Architecture & Planning:** UVM top-level architecture, 4 active/reactive + 1 passive output + 8 passive IP bind agents, TLM scoreboard matrix, `C1`–`C12` constraints, 30-feature VPlan (`F01`–`F30`), and Excel SVA specifications are complete.
- **Pending:** All SystemVerilog testbench implementation, sequences, SVA modules, coverage collector, tests, regression integration, and coverage closure under `verification/SB_TX/top_level/`.

---

## 3. Milestones & Detailed Steps (`M1` → `M7`)

| Milestone | Scope | Est. Focused Hours | Status |
| :--- | :--- | :---: | :---: |
| **M0** | Architecture, VPlan & Excel Assertions | — | **Done** |
| **M1** | Top-Level Shell, Interfaces & Agents (`enable_ip_envs = 0`) | 12–16h | Todo |
| **M2** | Scoreboard, SVA Bindings & Smoke Bring-Up (`CAT-01`: `F01`–`F03`) | 16–22h | Todo |
| **M3** | Coverage Collector & SBINIT Suite (`CAT-02`: `F04`–`F09`) | 12–16h | Todo |
| **M4** | RDI Ingress, Non-ACTIVE Protection & UIRB RARs (`CAT-03`–`CAT-05`: `F10`–`F18`) | 14–18h | Todo |
| **M5** | Arbitration, Credits, Non-PMO Framing & White-Box IP Envs (`CAT-06`–`CAT-09`: `F19`–`F28`) | 18–24h | Todo |
| **M6** | CDC Sweep, Full-System Stress & Regression Automation (`CAT-10`: `F29`–`F30`) | 10–14h | Todo |
| **M7** | Coverage Closure, Bug Signoff & Thesis/Results Capture | 12–16h | Todo |
| **Total Remaining** | **M1 through M7 (including bring-up & bug debug allowance)** | **94–126h** | — |

---

### M1: Top-Level Shell, Interfaces & Agents *(12–16h)*
**Goal:** Clean `vlog`/`vopt` and reset-clean empty simulation of the black-box UVM shell (`enable_ip_envs = 0`, `C12`).
1. **M1-1 — Directory Scaffold & `compile.f`:** Create `verification/SB_TX/top_level/{tb,components,sequences,tests,sva,sim}` and `compile.f` referencing `rtl/sb/tx/` and reused IP agents (`WR_Control_agent`, `PHY_agent`, `Decoder_U0_agent`).
2. **M1-2 — `sbtx_top_if` & `tb_top.sv` (`C1`):** Dual clock generators (`LCLK`, `SBCLK`) and **single-owner `RST_n`** (isolate `wr_control_sbtx_if.RST_n` and `pe_sbtx_if.rst_n` driver outputs onto unconnected dummy wires).
3. **M1-3 — New Top-Level Agents:**
   - `ctrl_sbinit_agent` (ACTIVE): `ctrl_sbinit_drv` (`state`, `send_pattern`, `pattern_detected`, `Progress_Stop`) + `top_status_out_mon` (pulse/edge-filtered status monitoring `C7` + `negedge RST_n` reset watcher `C1`).
   - `uirb_slave_agent` (REACTIVE): `uirb_req_out_mon` + reactive `uirb_slave_drv` driving `UIRB_done` and 64-bit `UIRB_response` with randomized latency.
   - `sb_serial_agent` (PASSIVE): `sb_serial_monitor` / LSB-first 64-bit deserializer on `txclk_sb`/`txdata_sb` (`C9`).
4. **M1-4 — Env, Config & Base Test:** Build `sbtx_top_env_cfg` (`enable_ip_envs = 0`), `sbtx_top_env`, `sbtx_top_vseqr`, and `sbtx_top_base_test`.
- **Exit Criteria:** Clean compile/elaboration; base test runs with clean `RST_n` `0 → 1` (no `X`).

---

### M2: Scoreboard, SVA Bindings & Smoke Bring-Up (`CAT-01`: F01–F03) *(16–22h incl. debug)*
**Goal:** First end-to-end checked transactions passing with SVA active and all 5 pre-flight waveform checks green.
1. **M2-1 — Beat-to-Packet Bridge (`C2`):** Build `d2d_pkt_to_beat_seq` (keeping `WR_Control_agent` untouched) and `sbtx_in_assembler` (filters `!lp_cfg_vld`, reassembles 2/4 beats, computes parity and RAR routing).
2. **M2-2 — Top Scoreboard (`sbtx_top_scoreboard`):**
   - 3 separate SB expected FIFOs (`exp_phy_sb_q`, `exp_d2d_sb_q`, `exp_sbinit_q`) with multi-head OOO matching (`C5`).
   - Dual `exp_*_q` / `act_*_q` calling `try_match()` on both `write_exp_*()` and `write_act_*()` (`C6`).
   - Per-signal status queues (`exp_rdi_crd_q`, `exp_uie_q`, `exp_pat_done_q`, `exp_pat_done_synch_q`, `exp_ser_done_q`) + `ser_done` empty-queue invariant (`C7`).
   - `flush_on_reset()` (`C1`), `wait_for_drain()` + mandatory `check_phase()` non-empty check (`C10`).
3. **M2-3 — SVA Modules & Bindings:** Implement `sbtx_top_sva` and `sbtx_internal_sva` from `SB_TX_Top_Functional_Requirements.xlsx` (including `C8` `comp_msg` check and `C4` `Priority_Lock` assertion) and bind in `tb_top.sv`.
4. **M2-4 — `CAT-01` Smoke Tests (`F01`–`F03`):** Implement and pass `sbtx_top_reset_default_test`, `sbtx_top_async_rst_mid_tx_test`, and `sbtx_top_sanity_bringup_test`.
5. **M2-5 — Smoke Waveform Pre-Flight & Bring-Up Debug:** Confirm all 5 waveform checks (`C1`, `C2`, `C6`, `C8`, `C9` bit 0/63 alignment, `C10` drain).
- **Exit Criteria:** `F01`–`F03` pass with 0 scoreboard/SVA errors and 0 leftover queue items.

---

### M3: Coverage Collector & SBINIT Handshake Suite (`CAT-02`: F04–F09) *(12–16h)*
**Goal:** Functional coverage collector active early and full SBINIT bring-up flow verified.
1. **M3-1 — Functional Coverage (`sbtx_top_coverage`, `C11`):** Connect to all 4 analysis streams (`sb_deserializer`, `uirb_req_out_mon`, `top_status_out_mon`, `sbtx_in_assembler`) and implement covergroups mapped to `F01`–`F30`.
2. **M3-2 — SBINIT Sequences & Tests (`F04`–`F09`):**
   - `F04`: `sbtx_top_sbinit_1ms_pattern_test` (1 ms alternating 64+32 UI bursts).
   - `F05`: `sbtx_top_sbinit_8ms_timeout_test` (8-window timeout & `patt_alarm` recovery).
   - `F06` & `F07`: `sbtx_top_sbinit_4x_post_detect_test` & `sbtx_top_sbinit_patt_det_timing_test` (4x skew tail, dual done pulses, pre-asserted/mid-burst/OFF-window `pattern_detected` corners).
   - `F08` & `F09`: `sbtx_top_sbinit_out_of_reset_test` & `sbtx_top_sbinit_done_and_reentry_test` (`SBINIT_out_of_Reset` loop, `ser_done` suppression, `SBINIT_done` FIFO drain, SBINIT re-entry).
- **Exit Criteria:** `F04`–`F09` pass cleanly; `cg_sbinit` coverage bins hit.

---

### M4: RDI Ingress, Non-ACTIVE Protection & Local UIRB RARs (`CAT-03`–`CAT-05`: F10–F18) *(14–18h)*
**Goal:** Complete D2D/RDI ingress, error injection, non-ACTIVE protection, and local register access verification.
1. **M4-1 — `CAT-03` RDI Framing & Parity (`F10`–`F14`):** All 13 valid opcodes (2- & 4-phase CR), zero-gap back-to-back 4-phase pipelined intake, control/data parity & `UIE` faults, illegal/reserved opcodes, corrupted completion without credit.
2. **M4-2 — `CAT-04` Non-ACTIVE Protection (`F15`–`F16`):** Non-ACTIVE remote RAR → 2-cycle UR completion; non-ACTIVE discard of local RARs, messages, and completions across all non-ACTIVE `LTSM_state` values.
3. **M4-3 — `CAT-05` Local UIRB RARs (`F17`–`F18`):** ACTIVE local 32b & 64b reads/writes via UIRB with randomized reactive `UIRB_done` latency and byte enables.
- **Exit Criteria:** `F10`–`F18` pass with scoreboard + SVA + `CAT-03`–`CAT-05` coverpoints hit.

---

### M5: Arbitration, Credits, Non-PMO Framing & White-Box IP Envs (`CAT-06`–`CAT-09`: F19–F28) *(18–24h incl. bug triage)*
**Goal:** Full datapath contention, credit return, safe drain, and white-box passive IP sub-environment checking.
1. **M5-1 — `CAT-06` Remote D2D & Sync FIFO (`F19`–`F20`):** ACTIVE remote D2D forwarding + 3-class Sync FIFO strict priority & atomicity.
2. **M5-2 — `CAT-07` PHY Messaging & Arbitration (`F21`–`F23`):** 1-/2-phase PHY messages, simultaneous PHY+D2D contention, and `F23` 2-cycle `Priority_Lock` + `PHY_Resend_Req` retry (`C3`, `C4`).
   - *Known RTL Risk (`C4`):* Target `Priority_Encoder_SBTX.sv#L53-L61` (`BOTH_ACTIVE` while `Priority_Lock == 1`). If confirmed as an RTL bug, log via GitHub issue tracker (`ucie-bug-tracker`) and re-verify after fix.
3. **M5-3 — `CAT-08` Credits (`F24`–`F25`):** 1-for-1 D2D credit accounting, exclusions, and concurrent multi-source credit accumulation & drain.
4. **M5-4 — `CAT-09` Non-PMO Framing & Drain (`F26`–`F28`):** 64+32 UI framing, LSB-first & glitch-free `txclk_sb`, `Progress_Stop` halt/drain, and `ser_done` suppression accuracy.
5. **M5-5 — Enable Passive IP Sub-Envs (`C12`):** Set `enable_ip_envs = 1` and connect the 4 white-box passive IP envs (`Decoder_SBTX_env`, `FIFO_SBTX_env`, `Priority_Encoder_SBTX_env`, `TX_FSM_SBTX_env`) on top of the green black-box suite.
- **Exit Criteria:** `F19`–`F28` pass with both top-level and passive IP scoreboards green.

---

### M6: CDC Sweep, Full-System Stress & Regression Automation (`CAT-10`: F29–F30) *(10–14h)*
**Goal:** One-command multi-seed regression with merged coverage.
1. **M6-1 — `F29` CDC Clock Ratio Sweep:** Sweep `LCLK`/`SBCLK` frequency & phase ratios, including non-adjacent `LTSM_state` jumps across `Gray_Synchronizer_U0`.
2. **M6-2 — `F30` Full-System CR Stress:** Long-run mixed-traffic constrained-random stress across multiple seeds.
3. **M6-3 — Regression Runner Integration:** Add `SB_TX_Top` to [scripts/uvm_regression_runner/regress.py](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/scripts/uvm_regression_runner/regress.py) & `regress_list.json` with multi-seed execution, pass/fail summary, and UCDB merge.
- **Exit Criteria:** Full 30-test suite executes via one command and passes across seed sweeps.

---

### M7: Coverage Closure, Bug Signoff & Thesis/Results Capture *(12–16h)*
**Goal:** Signoff-ready verification package and thesis artifacts.
1. **M7-1 — Coverage Hole Analysis:** Merge UCDB across regression; inspect functional coverage and code coverage (`bcest`) holes.
2. **M7-2 — Closure Tests & Waivers:** Add targeted closure tests for real holes; document justified waivers for excluded/unreachable bins (e.g., PMO, reserved opcodes).
3. **M7-3 — Bug Closure & SVA Audit:** Re-verify all RTL/TB fixes; verify zero disabled assertions without documented waivers.
4. **M7-4 — Signoff Dashboards & Thesis Capture:** Update Excel signoff dashboards (`SB_TX_Top_Verification_Features.xlsx` & `SB_TX_Top_Functional_Requirements.xlsx`) and capture coverage reports, waveforms, and bug logs for the thesis.
- **Exit Criteria:** Functional & code coverage targets met, 100% regression pass rate, signoff report & thesis figures captured.

---

## 4. Top Risks & Mitigations
1. **Multi-Driver `RST_n` Contention (`C1`):** Isolate reused IP driver resets on dummy wires; verify in first smoke waveform.
2. **`Priority_Encoder_SBTX.sv` Priority-Lock Edge Case (`C4`):** Explicitly target in `F23` + SVA; file GitHub bug early if triggered.
3. **`txclk_sb` Sampling Edge / Bit Shift (`C9`):** Verify bit 0 and bit 63 of `64'h5555_5555_5555_5555` in first smoke waveform before running full tests.
4. **White-Box Integration Noise (`C12`):** Keep `enable_ip_envs = 0` until M5 black-box tests are green.
5. **Late Coverage Holes (`C11`):** Build `sbtx_top_coverage` in M3 (not M7) and connect all 4 analysis streams.

---

## 5. Progress History
- **2026-12-21:** Initial execution plan created after M0 completion (Architecture, VPlan `F01`–`F30`, and Excel SVA specs done; 94–126 focused hours remaining across M1–M7). Schedule dates pending user intake (deadline, hours/week, off-days).
