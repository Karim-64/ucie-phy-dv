# `Async_fifo_SBTX` Functional Edits & Black-Box Verification Report

## 1. Verification Summary (QuestaSim 2024.1)

The pre-made UVM environment was adapted for **`Async_fifo_SBTX`** (`DATA_SIZE = 64`, `F_DEPTH = 64`, `P_SIZE = 7`, plus 3 sideband markers: `Data_Marker`, `D2D_PHY_Marker`, `Comp_Marker`) using **pure black-box methodology** (pin-only monitors, behavioral FIFO queue scoreboard, and pin-only SVA).

| UVM Test | Result | Scoreboard Summary | Notes |
| :--- | :---: | :--- | :--- |
| `async_fifo_sbrx_reset_test` | **PASS** | `183` checks, `0` errors | Coordinated & asymmetric resets pass |
| `async_fifo_sbrx_data_integrity_test` | **PASS** | `2661` checks, `0` errors | All 64-bit corner patterns + all 8 marker combinations pass |
| `async_fifo_sbrx_wrap_around_test` | **PASS** | `2617` checks, `0` errors | Full 7-bit pointer wrap (`128+` entries) passes when not hitting full/empty back-to-back |
| `async_fifo_sbrx_ovf_udf_test` | **PASS** *(after fix)* | `621` checks, `0` errors | Failed with `204` errors before Edits 1 & 2; passes cleanly after fixing `o_full`/`o_empty` lag |
| `async_fifo_sbrx_flags_test` | **PASS** *(after fix)* | `664` checks, `0` errors | Full/empty assertion & CDC deassertion pass cleanly |

---

## 2. Required RTL Functional Edits for `Async_fifo_SBTX`

### Edit 1 (CRITICAL — Bug — **FIXED**): 1-Cycle Delayed `o_full` Assertion & Runaway Overflow
- **File:** `RTL/sbtx_async_fifo/fifo_WR_SBTX.sv` (lines 16–52)
- **Root Cause:**
  `w_ptr` increments on `posedge w_clk`, while `gray_w_ptr` is registered from the *current* `w_ptr` on the **next** `posedge w_clk`. Because `full` is computed from `gray_w_ptr`:
  1. After the 64th write (`w_ptr` becomes `64`), `gray_w_ptr` is still `gray(63)` — so `o_full` remains **`0`** for one extra write cycle.
  2. A back-to-back 65th write is **accepted** while `o_full == 0`, silently overwriting `FIFO_MEM[0]` and advancing `w_ptr` to `65`.
  3. On the next edge `gray_w_ptr` becomes `gray(64)` (`o_full` pulses `1` for **1 cycle only**), and on the following edge `gray_w_ptr` becomes `gray(65)` — causing **`o_full` to drop back to `0` permanently**, allowing continuous runaway overwrites.
- **Observed in Simulation (`async_fifo_sbrx_ovf_udf_test`):**
  ```text
  UVM_ERROR @ 139000: OVERFLOW: DUT accepted write (o_full==0) while behavioral FIFO already has 64/64 entries
  UVM_ERROR @ 143000: OVERFLOW: DUT accepted write (o_full==0) while behavioral FIFO already has 65/64 entries
  UVM_ERROR @ 145000: OVERFLOW: DUT accepted write (o_full==0) while behavioral FIFO already has 66/64 entries
  ```
- **Recommended Functional Edit:**
  Compute the next binary pointer combinationally and register `gray_w_ptr` from `w_ptr_next` (standard Clifford Cummings async FIFO style) so `gray_w_ptr` and `w_ptr` stay aligned on the same clock edge:
  ```systemverilog
  logic [P_SIZE-1:0] w_ptr_next;
  logic [P_SIZE-1:0] gray_w_ptr_next;

  assign w_ptr_next      = w_ptr + ((!full && w_inc) ? 1'b1 : 1'b0);
  assign gray_w_ptr_next = (w_ptr_next >> 1) ^ w_ptr_next;

  always_ff @(posedge w_clk or negedge w_rstn) begin
    if (!w_rstn) begin
      w_ptr      <= '0;
      gray_w_ptr <= '0;
    end else begin
      w_ptr      <= w_ptr_next;
      gray_w_ptr <= gray_w_ptr_next;
    end
  end
  ```
  *Bonus:* This also removes 1 unnecessary cycle of CDC latency on `o_empty` deassertion.

---

### Edit 2 (CRITICAL — Bug — **FIXED**): 1-Cycle Delayed `o_empty` Assertion & Runaway Underflow
- **File:** `RTL/sbtx_async_fifo/fifo_RD_SBTX.sv` (lines 17–53)
- **Root Cause:**
  Exact mirror of Edit 1 on the read side. `gray_rd_ptr` lags `rd_ptr` by 1 read clock cycle, while `empty = (sync_wr_ptr == gray_rd_ptr)`:
  1. After reading the last valid word, `rd_ptr` equals `wr_ptr`, but `gray_rd_ptr` lags by 1 cycle, so `o_empty` remains **`0`**.
  2. A back-to-back read is **accepted**, advancing `rd_ptr` past `wr_ptr` (underflow).
  3. `o_empty` pulses `1` for 1 cycle and then **drops back to `0`**, allowing runaway underflow reads until the pointer wraps around.
- **Observed in Simulation (`async_fifo_sbrx_ovf_udf_test`):**
  ```text
  UVM_ERROR @ 295000: UNDERFLOW: DUT allowed read (o_empty==0) while behavioral FIFO is empty!
  UVM_ERROR @ 1453000..1485000: Continuous UNDERFLOW errors on every cycle
  ```
- **Recommended Functional Edit:**
  Register `gray_rd_ptr` from `rd_ptr_next` on the same clock edge:
  ```systemverilog
  logic [P_SIZE-1:0] rd_ptr_next;
  logic [P_SIZE-1:0] gray_rd_ptr_next;

  assign rd_ptr_next      = rd_ptr + ((!empty && r_inc) ? 1'b1 : 1'b0);
  assign gray_rd_ptr_next = (rd_ptr_next >> 1) ^ rd_ptr_next;

  always_ff @(posedge r_clk or negedge r_rstn) begin
    if (!r_rstn) begin
      rd_ptr      <= '0;
      gray_rd_ptr <= '0;
    end else begin
      rd_ptr      <= rd_ptr_next;
      gray_rd_ptr <= gray_rd_ptr_next;
    end
  end
  ```
  *Bonus:* This also removes 1 unnecessary cycle of CDC latency on `o_full` deassertion.

---

### Edit 3 (MEDIUM — Safety): Gate Combinational Read Outputs with `!o_empty`
- **File:** `RTL/sbtx_async_fifo/fifo_mem_SBTX.sv` (lines 73–80) and `RTL/sbtx_async_fifo/Async_FIFO_SBTX.sv`
- **Root Cause:**
  ```systemverilog
  always_comb begin
    r_data           = (r_inc) ? FIFO_MEM[r_addr]           : 'b0;
    r_Data_Marker    = (r_inc) ? Data_Marker_reg[r_addr]    : 'b0;
    r_D2D_PHY_Marker = (r_inc) ? D2D_PHY_Marker_reg[r_addr] : 'b0;
    r_Comp_Marker    = (r_inc) ? Comp_Marker_reg[r_addr]    : 'b0;
  end
  ```
  `r_data` and all three `r_*_Marker` outputs are gated only by `r_inc`, **not** by `!empty`. When `i_r_inc == 1` while `o_empty == 1` (or during `i_r_rstn == 0` if `i_w_rstn == 1`), stale memory data and markers are exposed on the outputs.
- **Recommended Functional Edit:**
  Pass `o_empty` into `fifo_mem_SBTX` as `r_empty` and gate the read mux with `(r_inc && !r_empty)`:
  ```systemverilog
  always_comb begin
    if (r_inc && !r_empty) begin
      r_data           = FIFO_MEM[r_addr];
      r_Data_Marker    = Data_Marker_reg[r_addr];
      r_D2D_PHY_Marker = D2D_PHY_Marker_reg[r_addr];
      r_Comp_Marker    = Comp_Marker_reg[r_addr];
    end else begin
      r_data           = '0;
      r_Data_Marker    = 1'b0;
      r_D2D_PHY_Marker = 1'b0;
      r_Comp_Marker    = 1'b0;
    end
  end
  ```

---

### Edit 4 (SPEC CHECK — Architecture): Confirm 0-Cycle Combinational vs. 1-Cycle Registered Read
- **File:** `RTL/sbtx_async_fifo/fifo_mem_SBTX.sv` (lines 73–80)
- **Current Behavior:** 0-cycle combinational read gated by `i_r_inc` (outputs `'0` when `i_r_inc == 0`).
- **Action Required:** Confirm with the SB_TX RTL consumer spec:
  - If the consumer expects **same-cycle data** when asserting `i_r_inc`, keep the combinational read (with Edit 3 applied).
  - If the consumer expects **1-cycle registered read** (matching `Asynch_fifo_SBRX` and friendly to synthesis timing / SRAM mapping), convert the `always_comb` block to `always_ff @(posedge r_clk or negedge r_rstn)`.

---

### Edit 5 (MINOR — Simulation Hygiene): Replace 2-State `bit` with 4-State `logic`
- **File:** `RTL/sbtx_async_fifo/Async_FIFO_SBTX.sv` (lines 27–28)
- **Current Code:**
  ```systemverilog
  bit [P_SIZE-2:0] r_addr , w_addr ;
  bit [P_SIZE-1:0] w2r_ptr , r2w_ptr ;
  ```
- **Issue:** Declaring internal interconnects as 2-state `bit` masks `X`/`Z` propagation during reset and power-up verification.
- **Recommended Edit:** Change `bit` to `logic`.

---

## 3. Summary of UVM Black-Box Testbench Adaptations Made

| File | Adaptation |
| :--- | :--- |
| `interfaces/async_fifo_sbrx_if.sv` | Added `i/o_Data_Marker`, `i/o_D2D_PHY_Marker`, `i/o_Comp_Marker` and explicit `#1step` clocking block skews |
| `packages/async_fifo_sbrx_pkg.sv` | Added `F_DEPTH = 64`, `P_SIZE = 7` parameters |
| `tb/tb_top.sv` | Instantiated `Async_fifo_SBTX`; replaced white-box SVA bind with pin-only `async_fifo_sbtx_assertions` |
| `RTL/async_fifo_sbtx_assertions.sv` | New pure black-box SVA module (reset flags, `i_r_inc == 0` zero-gating, X/Z checks, protocol covers) |
| `sequences/async_fifo_sbrx_sequence_item.svh` | Added 3 write marker `rand` fields and 3 read marker response fields |
| `components/async_fifo_sbrx_write_driver.svh` | Driven 3 write marker pins via `wr_drv_cb` |
| `components/async_fifo_sbrx_write_monitor.svh` & `read_monitor.svh` | Sampled all DUT pins (including markers) directly via `wr_mon_cb` / `rd_mon_cb` |
| `components/async_fifo_sbrx_scoreboard.svh` | Replaced depth-2 registered model with behavioral `F_DEPTH = 64` queue checking 64-bit data + 3 markers on 0-cycle read, idle zero-gating, and overflow/underflow |
| `components/async_fifo_sbrx_subscriber.svh` | Scaled pointer bins to 7-bit (`[0:127]`, wrap `127 => 0`), updated readback sampling to 0-cycle, added `marker_cg` |
| `sequences/*.svh` & `sim/compile.f` | Scaled fill/drain/wrap counts to `F_DEPTH = 64`, increased CDC wait to `6` cycles, randomized all 3 markers, and pointed `compile.f` to `RTL/sbtx_async_fifo/*.sv` |