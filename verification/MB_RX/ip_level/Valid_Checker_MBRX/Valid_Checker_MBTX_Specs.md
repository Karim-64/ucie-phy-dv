# Valid_Checker_MBRX — Specification

Main-Band **receive-side Valid Lane checker** (UCIe PHY). It watches one sampled UI of `RVLD_L` every clock, compares it against the fixed VALTRAIN pattern, and reports pass/fail for:

1. **Active-state framing** (`_ACTIVE`)
2. **MBINIT.REPAIRVAL** consecutive detection
3. **MBTRAIN** valid training (`VALVREF` / `VALTRAINCENTER` / `VALTRAINVREF`)

It is the single-lane counterpart of the Data Comparator.

---

## Spec references

| Document | Sections | What this block implements |
|---|---|---|
| **UCIe Specification Rev 3.0** | **§4.1.2** Valid Lane / VALTRAIN pattern | Expected pattern `1111_0000` (first UI = `1`) |
| | **§4.5.3.3.4** `MBINIT.REPAIRVAL` | 128 iterations; pass if **≥ 16 consecutive** error-free frames |
| | **§4.5.3.4.1** `MBTRAIN.VALVREF` | 128 iterations; pass if UI errors **≤** `Error_Threshold` |
| | **§4.5.3.4.6** `MBTRAIN.VALTRAINCENTER` | Same error-threshold test as VALVREF |
| | **§4.5.3.4.7** `MBTRAIN.VALTRAINVREF` | Same error-threshold test as VALVREF |
| | **§9.5.3.29** Valid training result table | Pass when **Errors ≤ Max Error Threshold** (RTL uses `<=`) |
| **Thesis §5, “Valid Checker”** | Active / RepairVal / MBTRAIN usages | Chunk pulses vs detection pulses |

`Universal_pkg` constants used by the RTL:

| Name | Value | Meaning |
|---|---|---|
| `Valid_Frame` | `8'b0000_1111` | Indexed `[Count]`; bit 0 is the first UI (`1`) → stream `1111_0000` |
| `FRAME_LENGTH` | 8 | UI per Valid frame |
| `Cons_Iterations` | 16 | Consecutive clean frames needed to pass REPAIRVAL |
| `Total_Iterations` | 128 | Frames per REPAIRVAL / MBTRAIN test |
| `WIDTH_DEGRADE_LENGTH` | 3 | Width of `Width_Degrade` |
| `ERROR_THRESHOLD_LENGTH` | 16 | Width of `Error_Threshold` / `Total_Errors` |
| `All_Lanes` | `3'b011` | Full x16 → **4-frame** ACTIVE chunk |
| `Least_Sig_Lanes` | `3'b001` | Lower x8 → **8-frame** ACTIVE chunk |
| `Most_Sig_Lanes` | `3'b010` | Upper x8 → **8-frame** ACTIVE chunk |

---

## Interface

```systemverilog
module Valid_Checker_MBRX #(parameter FRAME_LENGTH = 8) (
    input  logic        CLK,
    input  logic        RST_n,
    input  LTSM_states  LTSM_State,
    input  logic        Sampled_Bit,
    input  logic        Width_Degrade_Update,
    input  logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade,
    input  logic        Valid_EN,
    input  logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold,
    output logic        Seq_Done,
    output logic        Detec_succ,
    output logic        Valid_Frame_Error,
    output logic        Chunk_Error_Free,
    output logic        Chunk_Errored
);
```

### Inputs

| Signal | Width | Spec / role |
|---|---|---|
| `CLK` | 1 | Main Band receive clock. All sequential logic is **posedge** `CLK`. |
| `RST_n` | 1 | Active-low **asynchronous** reset. After reset: `Width_Degrade_reg = 3'b011`, `Chunk_Length = 4`, all counters/outputs = 0. |
| `LTSM_State` | 5 (`LTSM_states`) | PHY LTSM. Only five encodings do work (below). All others are idle. |
| `Sampled_Bit` | 1 | One UI of the Valid Lane (`RVLD_L`), sampled every clock. Compared to `Valid_Frame[Count]`. |
| `Valid_EN` | 1 | Checker enable (Enable Generator). `0` = idle: outputs and counters held at 0. |
| `Width_Degrade_Update` | 1 | Pulse: `Width_Degrade` is valid this cycle. Applied only if `!Test_Processing`. |
| `Width_Degrade` | 3 | Link width. **Legal:** `011` (x16, 4-frame chunk), `001` (lower x8, 8-frame), `010` (upper x8, 8-frame). Any other value is **illegal**. |
| `Error_Threshold` | 16 | Max accepted **UI** error count for MBTRAIN valid tests. `0` means any mismatch fails. |

### Outputs

All outputs are **one-cycle pulses** (self-cleared the next enabled cycle, or cleared in idle).

| Signal | When it pulses | Meaning |
|---|---|---|
| `Seq_Done` | End of an 8-UI frame in **`_ACTIVE` only** | Frame complete (Demapper may consume a chunk). **Not** pulsed during REPAIRVAL / MBTRAIN. |
| `Chunk_Error_Free` | End of an `_ACTIVE` chunk, all UI matched | Clean chunk |
| `Chunk_Errored` | End of an `_ACTIVE` chunk, ≥1 mismatch | Sticky error across the whole chunk |
| `Detec_succ` | End of 128th REPAIRVAL/MBTRAIN iteration, test passed | Detection / training success |
| `Valid_Frame_Error` | End of 128th REPAIRVAL/MBTRAIN iteration, test failed | Detection / training fail |

Pairs are mutually exclusive for a given chunk/test: `Chunk_Error_Free` xor `Chunk_Errored`; `Detec_succ` xor `Valid_Frame_Error`. Exactly one of the pair pulses, never both.

---

## Behavior

The checker is idle unless `Valid_EN == 1` **and** `LTSM_State` is one of the five working states. Idle clears outputs and test counters.

Combo compare every cycle (using the current UI index `Count`):

```
Frame_Error = (Sampled_Bit != Valid_Frame[Count])
```

VALTRAIN over 8 UI (`Count` 0→7): **`1 1 1 1 0 0 0 0`**.

### `_ACTIVE` — per-chunk framing (§4.1.2, thesis Active)

Runs only if `width_valid`: `Width_Degrade_reg` ∈ `{011, 001, 010}`. Illegal width → treated as idle (no counting, no pulses).

- **Frame** = 8 UI vs VALTRAIN. `Seq_Done` pulses on UI 7 of every frame.
- **Chunk** = `Chunk_Length` frames: **4** if `Width_Degrade_reg == 011`, **8** otherwise (legal x8).
- Any bad UI in any frame of the chunk sticks `Test_Failed`. At the last UI of the last frame, exactly one of `Chunk_Error_Free` / `Chunk_Errored` pulses, then `Test_Failed` and `Test_Processing` clear so the next chunk is independent.

### `_MBINIT_REPAIRVAL` — consecutive detection (§4.5.3.3.4)

- **128** frames (`Total_Iterations`).
- Consecutive clean-frame counter increments on a clean frame, **resets to 0** on any UI error in that frame. Once it reaches **16** it is held (success is sticky inside the window).
- After the 128th frame: `Detec_succ` if 16 consecutive cleans occurred anywhere in the window; else `Valid_Frame_Error`.
- `Seq_Done` is **not** pulsed (training must not write Demapper FIFO chunks).
- After the window, iteration/consecutive counters wrap to 0 so a back-to-back test with `Valid_EN` held is independent.

### `_MBTRAIN_VALVREF` / `_VALTRAINCENTER` / `_VALTRAINVREF` — error threshold (§4.5.3.4.1/6/7, §9.5.3.29)

Identical logic in all three states.

- 128 frames. **Every mismatched UI** increments `Total_Errors` (several bad UI in one frame all count).
- After the 128th frame: pass (`Detec_succ`) iff  
  `Total_Errors + Frame_Error <= Error_Threshold`  
  else `Valid_Frame_Error`.
- `Total_Errors` and the iteration counter wrap/clear at window end for back-to-back independence.
- `Seq_Done` is **not** pulsed.

### `_RESET`

Sets `Width_Degrade_reg = 3'b011`, `Chunk_Length = 4`. Test counters/outputs stay cleared (idle).

### Other `LTSM_states`, or `Valid_EN == 0`

Idle: all five outputs and internal test counters = 0.

### Width degrade

- `Width_Degrade_reg` updates only when `Width_Degrade_Update && !Test_Processing`. A pulse mid-chunk / mid-test is **dropped**, not deferred.
- `Chunk_Length` tracks the register: 4 for `011`, 8 for `001`/`010`.
- Illegal encodings (`000`, `100`–`111`) keep `width_valid = 0` so `_ACTIVE` does not run until a legal update is accepted.

---

## What the UVM tests cover

Virtual sequence: `valid_checker_mbrx_vseq` (`+UVM_TESTNAME=valid_checker_mbrx_base_test`). Plan file: `Valid_Checker_MBRX_VPlan.xlsx`.

| CAT | Sequence | Spec under test | Stimulus / checks |
|---|---|---|---|
| CAT-01 | `VC_active_chunk_seq` | §4.1.2 Active framing | Clean 4-frame chunk; error on first UI / last UI / middle frame; sticky multi-frame errors; 8-frame degraded chunk |
| CAT-01 | `VC_active_enable_then_drop_seq` | Enable Generator | Drop `Valid_EN` mid-chunk → idle; re-enable starts a new chunk |
| CAT-02 | `VC_width_degrade_seq` | Width / chunk length | Legal `011`/`001`/`010`; illegal encodings inhibit ACTIVE; update while idle vs **dropped** while `Test_Processing` |
| CAT-03 | `VC_repairval_seq` | §4.5.3.3.4 REPAIRVAL | 128 clean → pass; all errors → fail; never 16 consecutive → fail; 16 then later errors → **sticky pass**; 16 at end of window → pass |
| CAT-04 | `VC_mbtrain_seq` | §4.5.3.4.1/6/7, §9.5.3.29 | All three MBTRAIN states; `thresh = 0`; errors `<=` thresh pass; errors `>` thresh fail; multi-UI in one frame |
| CAT-05 | (covered in repairval / mbtrain / B2B) | Pulse & re-arm | 1-cycle `Detec_succ` / `Valid_Frame_Error`; back-to-back windows without dropping `Valid_EN` |
| CAT-06 | `VC_rst_seq`, `vc_idle_states_and_reset_seq`, `VC_active_state_change_seq` | Reset, idle LTSM, mode change | Async `RST_n`; idle states with `Valid_EN=1`; `_RESET` restores x16/4-frame; leave `_ACTIVE` mid-chunk |
| CAT-07 | `VC_random_seq` | Constrained-random | Weighted LTSM / width / threshold; `sampled_bit = VALTRAIN ^ inject_error` |

**Error injection** (`inject_error` on the sequence item): invert selected VALTRAIN UI(s) — single UI, multi-UI, whole frame, burst, sparse (breaks REPAIRVAL streak), first+last UI, random BER.

Scoreboard: cycle-accurate reference model of the RTL (including pulse self-clear, counter wrap, `width_valid` gate). Coverage collector samples the VC interface each cycle.

---

## How to run

From `sim/` (Questa/ModelSim):

```tcl
do run.do
```

`run.do` compiles `Universal_pkg` + DUT, the UVM package / interface / `tb_top`, runs `valid_checker_mbrx_base_test`, then dumps DUT code coverage and functional coverage.
