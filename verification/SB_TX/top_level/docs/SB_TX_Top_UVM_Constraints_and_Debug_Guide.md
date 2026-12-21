# SB_TX_Top — UVM Architecture Constraints & Quick Debug Guide

**Purpose:** Authoritative quick-reference checklist of architectural constraints, RTL gotchas, and common bring-up pitfalls for `SB_TX_Top` top-level UVM verification. Keep this open during bring-up and debug so every failure maps immediately to its root cause.

**Related Docs:**
- [SB_TX_Top_UVM_Architecture.drawio](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Architecture.drawio)
- [SB_TX_Top_Scoreboard_Architecture.svg](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Scoreboard_Architecture.svg)
- [SB_TX_Top_UVM_Agents_Mapping.xlsx](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Agents_Mapping.xlsx)
- [SB_TX_Top_Functional_Edits.md](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Functional_Edits.md)

---

## 1. Quick Debug Triage Table

| Failure Symptom | Most Likely Cause | Ref | First Thing to Check |
| :--- | :--- | :---: | :--- |
| `top_if.RST_n` goes `X` (red) in waveform | Multiple IP drivers driving reset (`wr_ctrl_drv` + `phy_drv` + `ctrl_drv`/`tb_top`) | **C1** | Check `tb_top.sv` reset wiring — only 1 owner may drive `top_if.RST_n`. |
| Reused `wr_ctrl_sb` crashes or mismatches after top integration | Changed `wr_ctrl_seqr` item type or modified IP agent | **C2** | Keep `wr_ctrl_seqr`/`wr_ctrl_drv` untouched (32-bit beats); split packets in `d2d_pkt_to_beat_seq`. |
| Missing PHY packet or duplicate PHY packet in `exp_phy_sb_q` | `PHY_Resend_Req` fired and either wasn't retried in `phy_drv`, or pushed twice via `seqr_aport` | **C3** | Confirm retry loop is inside `phy_drv` *before* `item_done()`, and check `PHY_Resend_Req` waveform. |
| PHY packet silently dropped during 2-cycle D2D-with-data transfer | `BOTH_ACTIVE` while `Priority_Lock == 1` asserts `D2D_Resend_Req` instead of `PHY_Resend_Req` | **C4** | Inspect `Priority_Encoder_SBTX.sv#L53-L61` and `pe_sbtx_sb` / `sbtx_internal_sva`. |
| False SB bus mismatch when PHY & D2D run concurrently | Comparing single flat FIFO instead of multi-head OOO (`exp_phy_sb_q` vs `exp_d2d_sb_q`) | **C5** | Verify `act_sb_q[0]` checks heads of `exp_phy_sb_q`, `exp_d2d_sb_q`, and `exp_sbinit_q`. |
| Reactive UIRB completion mismatch (off by 1 delta/cycle) | `write_dec_mon()` fired before `write_uirb_seqr()` (or vice versa) | **C6** | Ensure `try_match()` is called on **both** `write_exp_*()` and `write_act_*()`. |
| Leftover items in `exp_*_q` at end of test | Test dropped objection before 96-`SBCLK` serialization drained | **C10** | Call `top_scb.wait_for_drain()` before `phase.drop_objection(this)`. |
| Spurious duplicate status events (`UIE`, `pl_cfg_crd`, `ser_done`, `UIRB_RD_EN`) | Multi-cycle level sampled repeatedly without edge/valid filtering | **C7** | Check monitor pulse/edge filtering (`!prev && curr`) and verify separate per-signal queues. |
| `sb_deserializer` bits shifted by 1 bit or wrong endianness | `posedge txclk_sb` vs `negedge txclk_sb` race or MSB-first instead of LSB-first | **C9** | Check bit 0 & bit 63 in waveform; `Serializer_64_SBTX` is **LSB-first**, pattern is `64'h5555_5555_5555_5555`. |
| `comp_msg` passes in `decoder_sbtx_mon` but top port `ST_IF.comp_msg` is wrong | `decoder_sbtx_mon` taps pre-`demux_U0` `Output_Message` | **C8** | Check `demux_U0` wiring & SVA: `comp_msg_vld \|-> (ST_IF.comp_msg === Decoder_U0.Output_Message)`. |
| Top-level functional coverage stuck below 100% on RAR / `UIE` / `LTSM` | `sbtx_top_coverage` only connected to `sb_serial` output | **C11** | Connect `sbtx_top_coverage` to UIRB, status, and control/assembler streams too. |
| Day-1 bring-up buried in IP scoreboard mismatches | All 4 white-box `tlm_assembler`s enabled before top shell works | **C12** | Set `sbtx_top_env_cfg.enable_ip_envs = 0` until Phase 1 top shell is green. |

---

## 2. Detailed Constraints & Rules (`C1`–`C12`)

### C1 — Single-Owner `RST_n` (Multi-Driver Contention Hazard)
- **Fact in Repo:** Both [wr_control_sbtx_driver.svh](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/wr_control_sbtx/components/wr_control_sbtx_driver.svh#L35) and [pe_sbtx_PHY_driver.svh](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/Priority_Encoder_SBTX/components/PHY_agent/pe_sbtx_PHY_driver.svh#L31) drive `RST_n` / `rst_n` through their clocking blocks.
- **Constraint:** Exactly **one** component (`ctrl_sbinit_drv` or `tb_top`) drives `top_if.RST_n`. Do **not** wire `wr_control_sbtx_if.RST_n` or `pe_sbtx_if.rst_n` back onto `top_if.RST_n` — isolate those driver outputs on unconnected dummy wires and pass `top_if.RST_n` directly to the DUT and monitors.
- **Mid-Test Reset:** `top_status_out_mon` must watch `negedge top_if.RST_n` and immediately trigger `sbtx_top_scoreboard.flush_on_reset()` (clearing all `exp_*_q`, `act_*_q`, `pending_rar_q`, and assembler phase state).

### C2 — Reused IP Beat-Level Agents vs. Packet-Level Top Scoreboard
- **Fact in Repo:** [wr_control_sbtx_agent.svh](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/wr_control_sbtx/components/wr_control_sbtx_agent.svh#L41-L45) connects `wr_ctrl_seqr.seqr_aport` → `wr_ctrl_mon` using 32-bit `wr_control_sbtx_sequence_item` beats (1 per `LCLK`, including idle cycles).
- **Constraint:** Keep `WR_Control_agent` (`wr_ctrl_seqr`, `wr_ctrl_drv`, `wr_ctrl_mon`) **100% untouched**.
  - **Stimulus side:** Use a packet-to-beat helper sequence (`d2d_pkt_to_beat_seq`) called by `sbtx_top_vseq` to break 64b/128b packets into 2 or 4 single-cycle beats.
  - **Analysis side:** Use `sbtx_in_assembler` to filter `!lp_cfg_vld` idle cycles, reassemble 2/4 beats into complete packets, run parity/RAR routing, and push packet-level expected items to `sbtx_top_scoreboard`.

### C3 — `PHY_Resend_Req` Ownership & `phy_drv` Retry Rule
- **Fact in RTL:** In [Priority_Encoder_SBTX.sv](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Priority_Encoder_SBTX.sv#L53-L61), `PHY_Resend_Req` depends on the exact `LCLK` cycle overlap between a 2-cycle D2D-with-data `Priority_Lock` and `PHY_En`.
- **Constraint:**
  1. Do **not** predict `PHY_Resend_Req` in `sbtx_top_scoreboard` — verify its cycle-exact behavior in **`pe_sbtx_sb`** and **`sbtx_internal_sva`** (plus top-port connectivity `ST_IF.PHY_Resend_Req === Priority_Encoder_U0.PHY_Resend_Req`).
  2. Handle `PHY_Resend_Req` retry **inside `phy_drv`** (*after* `get_next_item()`, *before* `item_done()`) so `phy_enc_seqr.seqr_aport` fires **once** per PHY message and `sb_serial` observes it **once** after retry succeeds.

### C4 — Known RTL Edge Case in `Priority_Encoder_SBTX.sv`
- **Location:** [Priority_Encoder_SBTX.sv](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Priority_Encoder_SBTX.sv#L53-L61) & [L77-L111](file:///D:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Priority_Encoder_SBTX.sv#L77-L111).
- **Watch Out:** When `Priority_Lock == 1` (locked on `D2D_ONLY` for a 2-cycle D2D-with-data transfer) and **both** `D2D_En == 1` (data beat) and `PHY_En == 1` occur simultaneously (`Priorities == BOTH_ACTIVE`), `Priority_Lock` keeps `Last_Priority == D2D_ONLY` (ignoring `PHY_Data`), **yet line 59 asserts `D2D_Resend_Req <= 1'b1` and leaves `PHY_Resend_Req <= 1'b0`**.
- **Debug Action:** Target this exact scenario in `CAT-07` (`F23` `sbtx_top_arb_priority_lock_resend_test`) and write an explicit SVA assertion for `Priority_Lock && Last_Priority == D2D_ONLY && PHY_En |=> PHY_Resend_Req`. If it triggers, log it as a real RTL bug!

### C5 — Multi-Head OOO Matching on the Sideband Bus
- **Constraint:** Never merge PHY and D2D expected packets into a single unordered bag (that misses intra-stream swaps like `D2D#2` overtaking `D2D#1`).
- Keep **3 separate FIFO expected queues** for the Sideband Bus: `exp_phy_sb_q[$]`, `exp_d2d_sb_q[$]`, `exp_sbinit_q[$]`.
- Match `act_sb_q[0]` against **heads `[0]` only** across those 3 queues; if not found at head, search deeper (`index > 0`) to explicitly flag `INTRA_STREAM_REORDER_ERR`.

### C6 — Dual `exp_*_q` / `act_*_q` Race Immunity & `check_phase()` Drain
- **Constraint:** Maintain **both** `exp_*_q` and `act_*_q` per interface and call `try_match()` from **both** `write_exp_*()` and `write_act_*()`. This eliminates delta-cycle and 1-cycle ordering races (especially in the reactive UIRB → `Decoder_U0` completion path).
- **Mandatory `check_phase()`:** Flag `uvm_error` if **any** `exp_*_q` or `act_*_q` is non-empty at end-of-test (catches silent drops and spurious extra outputs). Stamp expected items with `$time` for a loose hang-detection watchdog.

### C7 — Per-Signal Status Queues & `ser_done` Invariant
- **Constraint:** Never combine `UIE`, `pl_cfg_crd`, `pattern_done`, `pattern_done_synch`, and `ser_done` into one shared status queue — they originate in different submodules and clock domains (`LCLK` vs `SBCLK`).
- Give each signal its own queue/counter (`exp_rdi_crd_q`, `exp_uie_q`, `exp_pat_done_q`, `exp_pat_done_synch_q`, `exp_ser_done_q`).
- Filter monitors to emit **once per pulse** (`!prev && curr` for multi-cycle levels).
- Whenever `ser_done` pulses, also assert `exp_phy_sb_q.size() == 0 && exp_d2d_sb_q.size() == 0` to catch premature `ser_done`.

### C8 — `decoder_sbtx_mon` Bypasses `demux_U0` on `comp_msg`
- **Fact in RTL:** In [SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L225-L236), `ST_IF.comp_msg_vld = Sel[1]` and `ST_IF.comp_msg = demux_U0.dout2`.
- **Constraint:** Because `decoder_sbtx_mon` taps `Decoder_U0.Output_Message` *before* `demux_U0`, add a 1-line SVA in `sbtx_internal_sva`:
  ```systemverilog
  assert property (@(posedge LCLK) disable iff (!RST_n)
    ST_IF.comp_msg_vld |-> (ST_IF.comp_msg === DUT.Decoder_U0.Output_Message));
  ```
  *(Or tap `top_if.comp_msg_vld` / `top_if.comp_msg` directly inside `top_status_out_mon`.)*

### C9 — `txclk_sb` Sampling Edge & LSB-First Deserialization
- **Fact in RTL:**
  - [Serializer_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Serializer_SBTX.sv#L35-L48): Shifts right on `posedge SBCLK`, outputs **`shift_reg[0]` (LSB-first)**.
  - [Clk_Gate_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Clk_Gate_SBTX.sv#L20-L27): Gates `SBCLK` with `Enable | Load` → `txclk_sb` toggles **only during the 64 active cycles**.
  - [Pattern_Generator_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Pattern_Generator_SBTX.sv#L15-L36): Outputs `1, 0, 1, 0, ...` → in LSB-first order collects to **`64'h5555_5555_5555_5555`**.
- **Constraint:** If reusing passive `serializer_sbtx_agent` with `.clk(top_if.txclk_sb)` and `.data_out(top_if.txdata_sb)` feeding `sb_deserializer`, **verify bit 0 and bit 63 in the first smoke waveform** (`serializer_sbtx_if.mon_cb` samples `@(posedge clk)`). If there is any 1-bit shift or clock-gate race, switch to a dedicated `sb_serial_monitor` sampling on `@(negedge top_if.txclk_sb)`.

### C10 — `SBCLK` Serialization Drain Time & Test Objections
- **Fact in RTL:** Each 64-bit word requires **64 active + 32 spacing = 96 `SBCLK` cycles** (128-bit message = 192 `SBCLK` cycles), and `SBCLK` is slower than `LCLK`.
- **Constraint:** Never drop test objections immediately after `vseq.start()` finishes. Call `top_scb.wait_for_drain(timeout)` in `sbtx_top_base_test` (waiting until all `exp_*_q` drain or timeout expires) before `phase.drop_objection(this)`.

### C11 — `sbtx_top_coverage` Must Not Rely Only on `sb_serial`
- **Constraint:** Local RARs, `UIE` parity drops, `LTSM_state` transitions, and `Progress_Stop` never appear on `txdata_sb`. Connect `sbtx_top_coverage` to `sb_deserializer` **plus** `uirb_req_out_mon`, `top_status_out_mon`, and `sbtx_in_assembler` (or `ctrl_sbinit_seqr`) so all 30 features (`F01`–`F30`) can close coverage cleanly.

### C12 — Phased Bring-Up via `sbtx_top_env_cfg.enable_ip_envs`
- **Constraint:** Do not wire all 4 white-box `tlm_assembler`s and passive IP sub-envs on Day 1. Gate their creation/connection with `sbtx_top_env_cfg.enable_ip_envs` so Phase 1 brings up the black-box top shell cleanly first, and Phase 3 enables the IP-level passive envs on top of an already-green simulation.

---

## 3. First Smoke Waveform Pre-Flight Checklist
Before debugging any complex test, check these 5 signals in the very first smoke waveform:
1. `top_if.RST_n` is clean `0 → 1` with **no `X`** (confirms C1).
2. First `lp_cfg` 2-phase packet assembles properly in `WR_Control_U0.Interface_Message` with `UIE == 0` (confirms C2 & parity).
3. First 64-bit word on `txclk_sb` / `txdata_sb` has **exact bit 0 and bit 63 match** in `sb_deserializer` (confirms C9).
4. First local RAR triggers `UIRB_RD_EN`/`UIRB_WR_EN` → reactive `UIRB_done` → `comp_msg_vld` + `comp_msg` + `pl_cfg_crd` (confirms C6 & C8).
5. `sbtx_top_scoreboard.check_phase()` prints **0 remaining items** across all queues and counters (confirms C10).
