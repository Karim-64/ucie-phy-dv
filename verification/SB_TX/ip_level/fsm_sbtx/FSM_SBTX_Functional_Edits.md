# TX_FSM_SBTX — RTL Functional Edits Log

**Module:** `TX_FSM_SBTX`
**Modified File:** [RTL/FSM_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv)
**Baseline Reference:** [rtl/sb/tx/FSM_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/FSM_SBTX.sv)

---

## Summary of Functional Edits

| # | Category | Summary | Status |
|---|---|---|---|
| **1** | Interface & State Encoding | Widened `OPCODE` from 2-bit `States` (`RESET_SBINIT`) to 3-bit `Universal_pkg::LTSM_state` (`RESET` vs. `SBINIT` vs. `MBINIT`..`TRAINERROR`). | Verified |
| **2** | Bug Fix (Trap #3) | Replaced live `~Send_Pattern` gating of `Ser_Done` with a latched `fifo_frame_reg` flag set on `FIFO_RD` and cleared on `Out_Reset_Mess`/`alarm_32`/`!RST_n`. | Verified |
| **3** | Bug Fix (Trap #2 & #5) | Added direct `Pattern_Not_Operational -> Pattern_Detected` transition on `Patt_Recev || Patt_Recev_reg`, reset `count_timer_times` upon entering `Pattern_Detected` or leaving `SBINIT`, and cleared `alarm_64_reg` on `alarm_1ms`. | Verified |
| **4** | Bug Fix (Trap #1) | Cleared `Patt_Recev_reg <= 'b0` alongside `Patt_Sent <= 'b0` whenever `OPCODE != SBINIT` so soft re-entry executes fresh pattern detection. | Verified |
| **5** | Bug Fix (Trap #4) | Checked live `Patt_Recev || Patt_Recev_reg` on `alarm_32` in `Pattern_Operational` to eliminate 1-frame (96-UI) slip on coincident `Patt_Recev && alarm_32`. | Verified |
| **6** | Simulation Hygiene | Added explicit `` `timescale 1ns/1ps `` to eliminate QuestaSim `vsim-3009 [TSCALE]` elaboration errors. | Verified |

---

## Edit 1 — 3-Bit `LTSM_state` `OPCODE` & Separation of `RESET` vs. `SBINIT`

### Root Cause
The original RTL declared `input logic [1:0] OPCODE` and grouped both `RESET` and `SBINIT` into a single 2-bit encoding (`RESET_SBINIT = 2'b10`). However, the LTSM controller outputs the 3-bit `Universal_pkg::LTSM_state` enum:

```systemverilog
typedef enum logic [2:0] {
  RESET       = 3'b000,   SBINIT      = 3'b001,
  MBINIT      = 3'b010,   MBTRAIN     = 3'b011,
  LINKINIT    = 3'b100,   ACTIVE      = 3'b101,
  PHYRETRAIN  = 3'b110,   TRAINERROR  = 3'b111
} LTSM_state;
```

Because `RESET` and `SBINIT` were merged, the FSM could not keep sideband TX quiescent during `RESET` while enabling SBINIT pattern training only in `SBINIT`.

### Functional Change
1. **Port width ([FSM_SBTX.sv:L19](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L19)):** Changed `input logic [1:0] OPCODE` to `input logic [2:0] OPCODE`.
2. **`IDLE` next-state logic ([FSM_SBTX.sv:L72-L108](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L72-L108)) & `IDLE` output logic ([FSM_SBTX.sv:L221-L249](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L221-L249)):**
   - `RESET` (`3'b000`): Forces `next_state = IDLE`, `FIFO_RD = 1'b0`, `Out_Reset_Mess = 1'b0` (all 7 outputs remain `0`; ignores both `Send_Pattern` and `!Empty_Flag`).
   - `SBINIT` (`3'b001`): Executes clock-pattern training (`Pattern_Operational` / `Pattern_Not_Operational` / `Pattern_Detected`), repeated `{SBINIT out of Reset}` (`Out_Reset_Mess`), and post-pattern `{SBINIT done}` FIFO draining (`FIFO_RD`).
   - `default` (`MBINIT`, `MBTRAIN`, `LINKINIT`, `ACTIVE`, `PHYRETRAIN`, `TRAINERROR`): Treated identically — ignores `Send_Pattern` and drains queued FIFO messages whenever `!Empty_Flag`.
3. **Pattern completion flag reset ([FSM_SBTX.sv:L341-L344](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L341-L344)):**
   - Changed `if (OPCODE != RESET_SBINIT)` to `if (OPCODE != SBINIT)` so `Patt_Sent` clears whenever leaving `SBINIT` (into either `RESET` or any operational/error state).

---

## Edit 2 — Fix Spurious / Suppressed `Ser_Done` Bug (`fifo_frame_reg`, Trap #3)

### Root Cause
Previously, `SERIALIZE` derived `Ser_Done` from the **live** `Send_Pattern` input pin on the `alarm_32` cycle:

```systemverilog
// Before (Buggy):
if (alarm_32) begin
  if (~Data_Marker_Out_reg & ~Send_Pattern)
    Ser_Done = 1'b1;
end
```

Because `Send_Pattern` is driven from the asynchronous `LCLK` controller through a 2-FF synchronizer, checking it live 96 cycles after loading the serializer caused two protocol violations:
1. **False `Ser_Done = 1` on `{SBINIT out of Reset}`:** When `Send_Pattern` dropped from `1 -> 0` mid-frame during an `Out_Reset_Mess` frame, `~Send_Pattern` became `1` at `alarm_32`, falsely pulsing `Ser_Done = 1` even though no FIFO word was popped. (Exposed directly by `sbtx_sanity_bringup_test` at Cycle 789.)
2. **Suppressed `Ser_Done = 0` on valid FIFO frames:** If `Send_Pattern` remained `1` transiently after `OPCODE` exited `SBINIT` (CDC skew or ignored negative control), `~Send_Pattern == 0` suppressed a valid `Ser_Done` completion pulse.

### Functional Change
Added a 1-bit sequential flag `fifo_frame_reg` ([FSM_SBTX.sv:L41](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L41), [L295-L299](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L295-L299), [L311-L335](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L311-L335)) that records the **actual source** of the in-flight `SERIALIZE` frame on the `IDLE -> SERIALIZE` dispatch cycle:

```systemverilog
// Sequential tracking:
if (!RST_n) begin
  ...
  fifo_frame_reg <= 'b0;
end else begin
  if (FIFO_RD) begin
    Data_Marker_Out_reg <= Data_Marker_Out;
    fifo_frame_reg      <= 1'b1;
  end
  if (Out_Reset_Mess)
    fifo_frame_reg <= 1'b0;

  if (alarm_32) begin
    alarm_64_reg        <= 'b0;
    Data_Marker_Out_reg <= 'b0;
    fifo_frame_reg      <= 'b0;
  end
end

// Combinational Mealy output in SERIALIZE:
if (alarm_32) begin
  if (fifo_frame_reg && ~Data_Marker_Out_reg)
    Ser_Done = 1'b1;
end
```

### Protocol Effect
- `Ser_Done` is guaranteed `0` at the end of every `{SBINIT out of Reset}` frame regardless of when `Send_Pattern` de-asserts.
- `Ser_Done` is guaranteed `1` at the end of every single-phase FIFO frame (`Data_Marker_Out == 0`) or 2-phase data word (`Data_Marker_Out == 0`), even if `Send_Pattern == 1` outside `SBINIT`.
- `Ser_Done` remains `0` at the end of a 2-phase header (`Data_Marker_Out == 1`).

---

## Edit 3 — Direct `Pattern_Not_Operational -> Pattern_Detected` on `Patt_Recev` + `count_timer_times` / `alarm_64_reg` Reset (Traps #2 & #5)

### Root Cause
Previously, `Pattern_Not_Operational` (`Pattern_Off`) ignored `Patt_Recev` and `Patt_Recev_reg` completely until `alarm_1ms` fired:

```systemverilog
// Before (Buggy):
Pattern_Not_Operational: begin
  if (~alarm_1ms) begin
    next_state = current_state;
  end else begin
    if (count_timer_times == TIMER_CYCLES - 1)
      next_state = IDLE;
    else
      next_state = Pattern_Operational;
  end
end
```

This caused three issues:
1. **False 8 ms timeout in the final `Pattern_Off` window (Trap #5 / UCIe 4.5.3.2 Step 5):** When `Patt_Recev` arrived during interval 7 (`count_timer_times == 7`), the FSM waited for `alarm_1ms` and exited to `IDLE` as a timeout instead of running the 4 post-detection iterations.
2. **Wasted quiet latency + 5 patterns instead of 4 in earlier `Pattern_Off` windows (intervals 1, 3, 5):** With no active pattern in flight during `Pattern_Off`, waiting until `alarm_1ms` and detouring through `Pattern_Operational` wasted up to 1 ms and transmitted an extra 5th pattern before `Patt_Cycle_Done`.
3. **Stale `count_timer_times` & stranded `alarm_64_reg` (Trap #2):** Leaving the 1 ms alternation loop into `Pattern_Detected` (or leaving `SBINIT`) did not reset `count_timer_times`, causing subsequent SBINIT attempts to time out early; likewise `alarm_64_reg` was not cleared on `alarm_1ms`.

### Functional Change
1. **Direct transition in `Pattern_Not_Operational` ([FSM_SBTX.sv:L134-L153](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L134-L153)):**
   ```systemverilog
   Pattern_Not_Operational: begin
     if (Patt_Recev || Patt_Recev_reg) begin
       next_state = Pattern_Detected;
     end else if (~alarm_1ms) begin
       next_state = current_state;
     end else begin
       if (count_timer_times == TIMER_CYCLES - 1)
         next_state = IDLE;
       else
         next_state = Pattern_Operational;
     end
   end
   ```
2. **Independent counter updates & reset on alternation exit ([FSM_SBTX.sv:L180-L207](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L180-L207)):**
   - Separated `count_timer_times` and `count_pattern_times` into independent `if` blocks inside `always_ff`.
   - Reset `count_timer_times <= 'b0` whenever `next_state == Pattern_Detected || OPCODE != SBINIT`.
3. **Clear `alarm_64_reg` on `alarm_1ms` ([FSM_SBTX.sv:L341-L344](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L341-L344)):**
   - Cleared `alarm_64_reg <= 'b0` alongside `patt_alarm_reg <= 'b0` on `alarm_1ms` so no stranded 32-UI gap flag carries into `Pattern_Detected` or the next `Pattern_Operational` window.

### Protocol Effect
- `Patt_Recev` arriving in **any** `Pattern_Off` window (intervals 1, 3, 5, or final interval 7) immediately drops `Start_1ms = 0`, jumps directly to `Pattern_Detected`, transmits exactly 4 post-detection 96-UI iterations, and pulses `Patt_Cycle_Done = 1`.
- Subsequent SBINIT bring-ups always start with a clean `count_timer_times == 0` (full 8 ms timeout).

---

## Edit 4 — Clear `Patt_Recev_reg` When Leaving `SBINIT` (Trap #1)

### Root Cause
Previously, leaving `SBINIT` only cleared `Patt_Sent` and left `Patt_Recev_reg` latched at `1` from the earlier bring-up:

```systemverilog
// Before (Buggy):
if (OPCODE != SBINIT) begin
  Patt_Sent <= 'b0;
end
```

During a soft re-bring-up without hardware reset (`post-SBINIT -> RESET -> SBINIT`), when `Send_Pattern` asserted with `Patt_Recev == 0`, `IDLE` evaluated `if (Patt_Recev || Patt_Recev_reg)` as true, skipped `Pattern_Operational` completely (`Start_1ms = 0`), jumped straight into `Pattern_Detected`, and proceeded to `SERIALIZE` without waiting for the partner's clock pattern. (Exposed directly by `sbtx_soft_reentry_reset_sbinit_test` at Cycle 2408.)

### Functional Change
Cleared `Patt_Recev_reg` alongside `Patt_Sent` whenever `OPCODE != SBINIT` ([FSM_SBTX.sv:L346-L350](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L346-L350)):

```systemverilog
// Reset Patt_Sent & Patt_Recev_reg when leaving SBINIT state
if (OPCODE != SBINIT) begin
  Patt_Sent      <= 'b0;
  Patt_Recev_reg <= 'b0;
end
```

### Protocol Effect
- Every soft re-entry into `SBINIT` (e.g., `TRAINERROR -> RESET -> SBINIT` without `RST_n`) starts with a clean `Patt_Recev_reg == 0` and enters `Pattern_Operational` properly to wait for fresh partner pattern detection.

---

## Edit 5 — Check Live `Patt_Recev || Patt_Recev_reg` on `alarm_32` in `Pattern_Operational` (Trap #4)

### Root Cause
In `Pattern_Operational`, the `alarm_32` exit check previously tested only the registered `Patt_Recev_reg` flag:

```systemverilog
// Before (Buggy):
if (alarm_32) begin
  if (Patt_Recev_reg)
    next_state = Pattern_Detected;
  else
    next_state = current_state;
end
```

When `Patt_Recev` asserted on the exact clock cycle `alarm_32` fired, `Patt_Recev_reg` was still `0` until after that clock edge, causing the FSM to miss the transition, stay in `Pattern_Operational`, and transmit an entire extra 96-UI frame (64 active + 32 idle cycles) before entering `Pattern_Detected`. (Exposed directly by `sbtx_patt_recev_mid_active_and_alarm32_test` at Cycle 1080.)

### Functional Change
Updated the `alarm_32` check in `Pattern_Operational` ([FSM_SBTX.sv:L118](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L118)) to check `Patt_Recev || Patt_Recev_reg` (matching `IDLE` and `Pattern_Not_Operational`):

```systemverilog
if (alarm_32) begin
  if (Patt_Recev || Patt_Recev_reg)
    next_state = Pattern_Detected;
  else
    next_state = current_state;
end
```

### Protocol Effect
- Eliminates the 96-UI (1-frame) slip when `Patt_Recev` arrives coincident with `alarm_32`, entering `Pattern_Detected` cleanly on the very next clock cycle.

---

## Edit 6 — Explicit Timescale Directive

- Added `` `timescale 1ns/1ps `` at [FSM_SBTX.sv:L13](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/ip_level/fsm_sbtx/RTL/FSM_SBTX.sv#L13) to align with the testbench (`tb_top.sv`, `fsm_sbtx_pkg.sv`, interfaces, and BFMs) and prevent QuestaSim `vsim-3009 [TSCALE]` loading errors.

---

## Verification Status

| Test | Seed | Result | Cycles Checked | Mismatches |
|---|---|---|---|---|
| `sbtx_sanity_bringup_test` (`T01`) | `101` | **PASS** | `1002` | `0` |
| `sbtx_patt_recev_in_pattern_off_test` (`T04`) | `401` | **PASS** | `16426` | `0` |
| `sbtx_soft_reentry_reset_sbinit_test` (`T06`) | `601` | **PASS** | `3186` | `0` |
| `sbtx_patt_recev_mid_active_and_alarm32_test` (`T08`) | `801` | **PASS** | `1468` | `0` |

> **Note:** Run the full 17-test regression (`python regress.py -j 4 --html-cov`) to verify end-to-end closure across all remaining VPlan tests and functional/code coverage targets.
