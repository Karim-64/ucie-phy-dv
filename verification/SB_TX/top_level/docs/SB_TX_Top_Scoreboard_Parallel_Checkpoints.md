# SB_TX_Top Scoreboard — Parallel Development Context & Checkpoints

> **Purpose:** Self-contained handoff and checkpoint guide for two engineers (and their AI coding agents) building `sbtx_top_scoreboard` in parallel with **zero Git merge conflicts**. Read this document before editing any scoreboard file.

---

## 1. Agent Working Protocol (Read First)

1. **Identify your active track** before editing anything:
   - **Track A (SBCLK Serial Bus, SBINIT Bring-up & Lifecycle)** → edit **ONLY** `sbtx_top/components/sbtx_top_sb_serial_impl.svh`.
   - **Track B (LCLK D2D Decode, UIRB, Completions & Control Monitor)** → edit **ONLY** `sbtx_top/components/sbtx_top_sb_lclk_impl.svh`.
2. **Treat `sbtx_top/components/sbtx_top_scoreboard.svh` as a frozen shared contract.**
   - Do **not** modify types, FIFO names, shared variables, or `extern` prototypes in `sbtx_top_scoreboard.svh` unless both engineers explicitly agree to a shared-contract commit.
   - Never edit the other track's `*_impl.svh` file.
3. **Incremental checkpoint discipline:**
   - Implement **one checkpoint at a time** in order (`A1 → A6` or `B1 → B5`).
   - Do **not** dump all checkpoints at once; verify each checkpoint compiles cleanly and meets its **Exit Criteria** before moving on.
   - Update the `[ ]` → `[x]` status box in this file when a checkpoint is verified.
4. **Compile & verify command** (run from `verification/SB_TX/top_level/sbtx_top/sim/`):
   ```powershell
   vlog -sv -f compile.f
   vsim -c -do "run -all; quit -f" work.tb_top +UVM_TESTNAME=sbtx_top_base_test +UVM_VERBOSITY=UVM_MEDIUM
   ```
5. **Reference docs in this folder:**
   - Hardware/UVM pin map: `docs/SB_TX_Top_DUT_Agents_Hardware_Map.svg`
   - Architecture context: `docs/SB_TX_Top_UVM_Architecture_Context.md`
   - Constraints & debug gotchas: `docs/SB_TX_Top_UVM_Constraints_and_Debug_Guide.md`

---

## 2. Architecture Snapshot (7 Boundary Agents → 10 Scoreboard FIFOs)

### Clocks & Resets
- **`LCLK`:** 4 ns period (driven by `tb_top`). Reset: `RST_n` (driven solely by `ctrl_agt`).
- **`SBCLK`:** 10 ns period (driven by `tb_top`). Reset: `SB_RST_n` (driven solely by `sbrx_sbinit_agt`).

### Scoreboard File Layout (`extern` Split)
| File (under `sbtx_top/components/`) | Role | Owner |
|---|---|---|
| `sbtx_top_scoreboard.svh` | Frozen contract: constants, structs, 10 exports/FIFOs, shadow state, queues, counters, `build_phase`, `connect_phase`, `run_phase`, `extern` prototypes, and `` `include `` of both impl files after `endclass` | **Shared (Frozen)** |
| `sbtx_top_sb_serial_impl.svh` | SBCLK serial bus, SBINIT bring-up, PHY predictor, multi-head OOO matcher, reset flush, drain, `check_phase`, `report_phase` | **Track A** |
| `sbtx_top_sb_lclk_impl.svh` | LCLK control monitor, completion monitor/matcher, D2D packet classifier, UR formatter, UIRB monitor/predictor/matcher | **Track B** |

### The 10 Scoreboard Analysis FIFOs (Exact Names in `sbtx_top_scoreboard.svh`)

**Input / Stimulus FIFOs (5):**
| FIFO Handle | Item Type | Clock | Source Agent / Pins | Consuming Loop (Owner) |
|---|---|---|---|---|
| `sb_ctrl_seqr_fifo` | `sbtx_top_ctrl_sequence_item` | `LCLK` | `ctrl_agt.seqr`: `RST_n`, `State[2:0]`, `Send_Pattern`, `Progress_Stop` | `ctrl_seqr_loop()` (**Track A**) |
| `sb_sbrx_sbinit_seqr_fifo` | `sbtx_top_sbrx_sbinit_sequence_item` | `SBCLK` | `sbrx_sbinit_agt.seqr`: `SB_RST_n`, `Pattern_Detected` | `sbrx_seqr_loop()` (**Track A**) |
| `sb_pe_phy_seqr_fifo` | `pe_sbtx_PHY_sequence_item` | `LCLK` | `pe_env.PHY_agt.seqr`: `en`, `data[63:0]`, `data_marker` | `phy_input_loop()` (**Track A**) |
| `sb_wr_control_pkt_fifo` | `wr_control_sbtx_sequence_item` | `LCLK` | `wr_control_env` (assembled pkt): `Interface_Message[63:0]`, `FIFO_WR`, `UIE`, markers | `d2d_input_loop()` (**Track B**) |
| `sb_dec_uirb_seqr_fifo` | `Decoder_SBTX_uirb_sequence_item` | `LCLK` | `decoder_env.uirb_agt.seqr`: `uirb_done`, `uirb_resp[63:0]` | `uirb_seqr_loop()` (**Track B**) |

**Output / Monitor FIFOs (5):**
| FIFO Handle | Item Type | Clock | Source Agent / Pins | Consuming Loop (Owner) |
|---|---|---|---|---|
| `sb_ctrl_mon_fifo` | `sbtx_top_ctrl_sequence_item` | `LCLK` | `ctrl_agt.mon`: `pl_cfg_crd`, `UIE`, `Pattern_Done_Synch`, `Ser_Done`, `PHY_Resend_Req` | `ctrl_mon_loop()` (**Track B**) |
| `sb_sbrx_mon_fifo` | `sbtx_top_sbrx_sbinit_sequence_item` | `SBCLK` | `sbrx_sbinit_agt.mon`: `Pattern_Done` | `sbrx_mon_loop()` (**Track A**) |
| `sb_sbrx_comp_mon_fifo` | `sbtx_top_sbrx_comp_sequence_item` | `LCLK` | `sbrx_comp_agt.mon` (PASSIVE): `Comp_Vld`, `Completion_Message[63:0]` | `sbrx_comp_mon_loop()` (**Track B**) |
| `sb_sb_serial_mon_fifo` | `sbtx_top_sb_serial_sequence_item` | `SBCLK` | `sb_serial_agt.mon` (PASSIVE): deserialized LSB-first `data[63:0]` | `sb_serial_mon_loop()` (**Track A**) |
| `sb_uirb_mon_fifo` | `Decoder_SBTX_uirb_sequence_item` | `LCLK` | `decoder_env.uirb_agt.mon`: `uirb_rd_en`, `uirb_wr_en`, `uirb_addr[23:0]`, `uirb_be[7:0]`, `uirb_data[63:0]` | `uirb_mon_loop()` (**Track B**) |

---

## 3. Shared Handoff Contract Between Track A and Track B

Keep these 4 cross-track interfaces strictly aligned:

1. **Control State (`Track A writes → Track B reads`):**
   - `cur_state` (`LTSM_state_e`: `RESET`, `SBINIT`, `MBINIT`, `MBTRAIN`, `LINKINIT`, `ACTIVE`, `PHYRETRAIN`, `TRAINERROR`).
   - Track B reads `cur_state` in `d2d_input_loop()` to distinguish `ACTIVE` vs non-`ACTIVE` (UR completion path).
2. **Remote D2D Serial Packets (`Track B pushes → Track A matches`):**
   - Track B's `d2d_input_loop()` assembles `sb_pkt_t` (`words[$]` = 1 or 2 words, `emit_time = $realtime`, `src_tag` = `D2D_REQ_PKT` / `D2D_RAR_PKT` / `D2D_COMPL_PKT`), pushes it into `exp_d2d_req_q` / `exp_d2d_rar_q` / `exp_d2d_compl_q`, and calls `try_match_sb()`.
3. **`Pattern_Done_Synch` Counter (`Track A increments exp → Track B increments act`):**
   - Track A's `sbrx_seqr_loop()` increments `exp_pat_synch_cnt` when `Pattern_Detected` fires in `SBINIT`.
   - Track B's `ctrl_mon_loop()` increments `act_pat_synch_cnt` when `Pattern_Done_Synch` pulses on `LCLK`, then fires `-> drain_ev`.
4. **Reset & Drain (`Track A owns lifecycle → covers all Track A + Track B queues/counters`):**
   - `flush_on_reset()`, `is_drained()`, and `check_phase()` in `sbtx_top_sb_serial_impl.svh` already clear and audit all 10 queues (`exp_phy_q`, `exp_d2d_*_q`, `act_sb_q`, `exp_comp_q`, `act_comp_q`, `exp_uirb_req_q`, `act_uirb_req_q`, `pending_rar_q`) and all 4 counter pairs (`pat_done`, `pat_synch`, `rdi_crd`, `uie`).

### Verified RTL Constants & Critical Rules
- `SBINIT_PATTERN_WORD = 64'h5555_5555_5555_5555` (LSB-first serialized on `SBTX_DATA`).
- `SBINIT_OUT_OF_RST_WORD = 64'h0600_0100_0024_4012` (sent after `Pattern_Done` in `SBINIT`).
- `FSM_SBTX.sv`:
  - In `RESET`, `next_state = IDLE` (`FIFO_RD = 0`) — zero words may appear on `SBTX_DATA`.
  - Leaving `SBINIT` (`OPCODE != SBINIT`, lines 346–350) clears `Patt_Sent <= 0` and `Patt_Recev_reg <= 0`.
- `Decoder_SBTX.sv` (lines 246–262):
  - When `state != ACTIVE`: `Credit = (~Comp_Marker_Out) ? 1'b1 : 1'b0`.
  - If `Remote_RAR` outside `ACTIVE`: drives 2-beat UR completion (`Sel = 2'b10`, `Format_Comp(..., Completion_With_64b_Data, 1'b1)` + echoed `pack_reg`).
- `Credits_Handler_SBTX.sv` (line 17):
  - `dec_crd = (Comp_Sent & ~prev_comp_sent) | Credit;` — drives `pl_cfg_crd` for 1 `LCLK` cycle per accumulated credit.

---

## 4. Track A Checkpoints — SBCLK Serial Bus & Bring-up
**File:** `sbtx_top/components/sbtx_top_sb_serial_impl.svh`

- [x] **Checkpoint A1 — Control Predictor & Reset Infrastructure (`ctrl_seqr_loop`, `flush_on_reset`, `is_drained`, `wait_for_drain`, `check_phase`, `report_phase`)**
  - **Status:** Implemented.
  - **Behavior:** Skips X on `RST_n`, flushes all state/queues/counters on `RST_n == 0`, resets SBINIT flags when leaving `SBINIT`, and updates `cur_state`, `cur_send_pattern`, `cur_progress_stop`.
  - **Exit Criteria:** Compiles cleanly with `vlog -sv -f compile.f`.

- [ ] **Checkpoint A2 — SBINIT Handshake (`sbrx_seqr_loop`, `sbrx_mon_loop`)**
  - **Implement:**
    - `sbrx_seqr_loop()`: skip `$isunknown(item.SB_RST_n)`; if `item.SB_RST_n == 0`, clear `pat_detected_seen`, `pat_done_seen`, `pat_words_after_det`, `out_of_rst_words_seen`. When `cur_state == SBINIT && item.Pattern_Detected == 1'b1 && !pat_detected_seen`, set `pat_detected_seen = 1'b1`, `exp_pat_done_cnt++`, `exp_pat_synch_cnt++`.
    - `sbrx_mon_loop()`: detect `item.Pattern_Done == 1'b1` (edge/pulse guarded so a multi-cycle high isn't double-counted), set `pat_done_seen = 1'b1`, `act_pat_done_cnt++`, error if `act_pat_done_cnt > exp_pat_done_cnt`, fire `-> drain_ev`.
  - **Exit Criteria:** SBINIT bring-up simulation ends with `exp_pat_done_cnt == act_pat_done_cnt == 1` and 0 errors.

- [ ] **Checkpoint A3 — SBINIT Serial Bus Checker (`sb_serial_mon_loop` — Layer 1)**
  - **Implement:**
    - While `cur_state == RESET`: any deserialized word is a `uvm_error` (`error_count++`).
    - While `cur_state == SBINIT && !pat_done_seen`: expect `item.data === SBINIT_PATTERN_WORD` (`pass_count++` on match, `uvm_error` on mismatch); if `pat_detected_seen`, increment `pat_words_after_det`.
    - While `cur_state == SBINIT && pat_done_seen`: if `item.data === SBINIT_OUT_OF_RST_WORD`, increment `out_of_rst_words_seen` and `pass_count++`; otherwise push `item.data` to `act_sb_q` and call `try_match_sb()`.
    - Outside `RESET`/`SBINIT`: push `item.data` to `act_sb_q` and call `try_match_sb()`.
  - **Exit Criteria:** Full SBINIT bring-up (pattern → `Pattern_Detected` → 4× tail → `Pattern_Done` → `SBINIT_out_of_Reset_Message`) runs with `error_count == 0` and clean `check_phase()`.

- [ ] **Checkpoint A4 — PHY Packet Predictor (`phy_input_loop`)**
  - **Implement:**
    - Consume `sb_pe_phy_seqr_fifo`. When `item.en === 1'b1` (and `cur_state != RESET`):
      - Handle 1-word packets (`item.data_marker == 1'b0`) vs 2-word packets (`item.data_marker == 1'b1`, buffering word 0 until word 1 arrives, or pushing both words into `sb_pkt_t.words`).
      - Tag `src_tag = PHY_PKT`, `emit_time = $realtime`, push to `exp_phy_q`, and call `try_match_sb()`.
  - **Exit Criteria:** `exp_phy_q` accurately reflects 64-bit and 128-bit PHY packets driven by `pe_sbtx_PHY_driver`.

- [ ] **Checkpoint A5 — Multi-Head OOO Serial Matcher (`try_match_sb` — Layer 2)**
  - **Implement:**
    - Loop while `act_sb_q.size() > 0`:
      - Compare `act_sb_q[0]` against `words[0]` of the head of `exp_phy_q`, `exp_d2d_req_q`, `exp_d2d_rar_q`, and `exp_d2d_compl_q`.
      - On match: pop `act_sb_q[0]` and `words[0]` of the matched head; if `words.size() == 0`, pop that packet from its queue, `pass_count++`, `-> drain_ev`.
      - On mismatch (no head matches): log `uvm_error` showing actual hex vs all non-empty queue heads, `error_count++`, pop `act_sb_q[0]`.
  - **Exit Criteria:** Sending 2–3 mixed 64b/128b PHY packets outside `RESET` passes with `error_count == 0` and 0 leftover items in `check_phase()`.

- [ ] **Checkpoint A6 — 128-Bit Atomic Lock & Test Drain (`try_match_sb` Layer 4 + `sbtx_top_base_test.svh`)**
  - **Implement:**
    - When matching word 0 of a 2-word packet, set `sb_128b_locked = 1'b1` and `sb_locked_src = <matched_src>`. On the next `act_sb_q[0]`, **only** check `sb_locked_src`'s head (detecting illegal interleaving inside a 128-bit packet), then clear `sb_128b_locked = 1'b0`.
    - Add `env.sb.wait_for_drain();` in `sbtx_top_base_test.svh` before `phase.drop_objection(this)`.
  - **Exit Criteria:** Back-to-back 128b PHY + D2D traffic passes with atomic lock enforced and clean drain before test exit.

---

## 5. Track B Checkpoints — LCLK D2D, UIRB, Completions & Control Monitor
**File:** `sbtx_top/components/sbtx_top_sb_lclk_impl.svh`

- [ ] **Checkpoint B1 — Control Monitor Pin Counters (`ctrl_mon_loop`)**
  - **Implement:**
    - Consume `sb_ctrl_mon_fifo`.
    - Detect rising edges / 1-cycle pulses on:
      - `item.Pattern_Done_Synch` → `act_pat_synch_cnt++`
      - `item.pl_cfg_crd` → `act_rdi_crd_cnt++`
      - `item.UIE` → `act_uie_cnt++`
      - `item.Ser_Done` → `ser_done_cnt++`
    - Fire `-> drain_ev` whenever any counter increments.
  - **Exit Criteria:** SBINIT bring-up test passes with `exp_pat_synch_cnt == act_pat_synch_cnt == 1` and 0 false double-counts.

- [ ] **Checkpoint B2 — Completion Monitor & Matcher (`sbrx_comp_mon_loop`, `try_match_comp`)**
  - **Implement:**
    - `sbrx_comp_mon_loop()`: consume `sb_sbrx_comp_mon_fifo`; when `item.Comp_Vld === 1'b1`, push `item.Completion_Message` to `act_comp_q` and call `try_match_comp()`.
    - `try_match_comp()`: while `exp_comp_q.size() > 0 && act_comp_q.size() > 0`, pop both heads; increment `pass_count` + fire `-> drain_ev` on match, or `uvm_error` + `error_count++` on mismatch.
  - **Exit Criteria:** Verified unit/directed test showing `Comp_Vld` beats are captured and matched cleanly against `exp_comp_q`.

- [ ] **Checkpoint B3 — D2D Packet Classifier, Credits, UIE & Non-ACTIVE UR (`d2d_input_loop`, `format_ur_comp`)**
  - **Implement:**
    - `format_ur_comp(logic [DATA_WIDTH-1:0] req_hdr)`: replicate `Decoder_SBTX.sv` `Format_Comp(..., Completion_With_64b_Data, 1'b1)` bit-for-bit (swap `srcid`/`dstid`, set `UR` status, preserve `tag`, compute `cp`/`dp` parity).
    - `d2d_input_loop()`: consume `sb_wr_control_pkt_fifo`:
      1. If `item.UIE === 1'b1`: `exp_uie_cnt++`, `continue`.
      2. If `item.FIFO_WR !== 1'b1`: `continue`.
      3. If `cur_state != ACTIVE`:
         - If `!item.Comp_Marker`: `exp_rdi_crd_cnt++`.
         - If Remote RAR: push `format_ur_comp(hdr)` + echoed data beat to `exp_comp_q`, call `try_match_comp()`.
      4. If `cur_state == ACTIVE`:
         - **Remote D2D (Req / Compl / Remote RAR):** assemble 1-word or 2-word `sb_pkt_t`, push to `exp_d2d_req_q` / `exp_d2d_compl_q` / `exp_d2d_rar_q`, increment `exp_rdi_crd_cnt` if `!item.Comp_Marker`, call `try_match_sb()`.
         - **Local UIRB RAR:** pack `uirb_req_t` (`is_rd`, `is_wr`, `addr`, `be`, `data`, `orig_hdr`, `emit_time`), push to `exp_uirb_req_q` and `pending_rar_q`, call `try_match_uirb()`.
  - **Exit Criteria:** Illegal opcode (UIE), non-`ACTIVE` Remote RAR (UR completion + `pl_cfg_crd`), and `ACTIVE` Remote D2D credit counts all pass with `error_count == 0`.

- [ ] **Checkpoint B4 — Local UIRB Round-Trip (`uirb_mon_loop`, `uirb_seqr_loop`, `try_match_uirb`)**
  - **Implement:**
    - `uirb_mon_loop()`: consume `sb_uirb_mon_fifo`; when `item.uirb_rd_en === 1'b1 || item.uirb_wr_en === 1'b1`, pack `uirb_req_t` into `act_uirb_req_q` and call `try_match_uirb()`.
    - `try_match_uirb()`: compare heads of `exp_uirb_req_q` vs `act_uirb_req_q` (`is_rd`, `is_wr`, `addr`, `be`, and `data` for writes); `pass_count++` / `error_count++`, `-> drain_ev`.
    - `uirb_seqr_loop()`: consume `sb_dec_uirb_seqr_fifo`; when `item.uirb_done === 1'b1`, pop oldest `pending_rar_q`, build SC completion header (plus 64b `item.uirb_resp` beat for reads), push to `exp_comp_q`, increment `exp_rdi_crd_cnt`, and call `try_match_comp()`.
  - **Exit Criteria:** Local UIRB 32-bit/64-bit reads and writes pass end-to-end across `uirb_mon`, `sbrx_comp_mon`, and `pl_cfg_crd` with `error_count == 0`.

- [ ] **Checkpoint B5 — Full Two-Track Integration Regression**
  - **Action:** Merge `sb-track-a` and `sb-track-b` into main branch.
  - **Exit Criteria:** Mixed traffic (SBINIT bring-up → `ACTIVE` PHY + Remote D2D + Local UIRB + UIE + non-`ACTIVE` UR + mid-run reset) passes with `UVM_ERROR : 0`, `UVM_FATAL : 0`, and all 10 queues empty in `check_phase()`.

---

## 6. Quick Git Workflow

```bash
# 1. Once on shared base branch (after verifying vlog -sv -f compile.f):
git add components/sbtx_top_scoreboard.svh components/sbtx_top_sb_serial_impl.svh components/sbtx_top_sb_lclk_impl.svh docs/SB_TX_Top_Scoreboard_Parallel_Checkpoints.md
git commit -m "sbtx_top: split scoreboard into parallel Track A/B extern files"

# 2. Engineer A:
git checkout -b sb-track-a   # edits ONLY sbtx_top_sb_serial_impl.svh

# 3. Engineer B:
git checkout -b sb-track-b   # edits ONLY sbtx_top_sb_lclk_impl.svh
```
