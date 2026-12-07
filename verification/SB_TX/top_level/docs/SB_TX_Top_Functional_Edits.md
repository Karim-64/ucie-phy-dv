# SB_TX Top-Level & Submodule Integration — Functional Edits Log

**Scope:** Functional RTL fixes and interface/CDC realignments applied directly during `SB_TX` top-level integration (excluding the verified IP-level RTL copies brought in from `verification/SB_TX/ip_level/*/RTL/`).  
**Modified Files:**
- [rtl/sb/tx/SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv)
- [rtl/sb/tx/Decoder_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Decoder_SBTX.sv)
- [rtl/sb/tx/Credits_Handler_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Credits_Handler_SBTX.sv)

**Verification Status:** Full `SB_TX_Top` compilation (`vlog`) and elaboration (`vopt`) across all 24 `rtl/sb/tx/` files + `Universal_pkg.sv` passed with **0 Errors, 0 Warnings**.

---

## Summary Table

| # | File(s) | Category | Summary |
| :---: | :--- | :--- | :--- |
| **1** | `SB_TX_TOP.sv` | Interface & Width Alignment | Widened `State` and `OPCODE` from 2-bit to 3-bit (`LTSM_state`) and updated `Gray_Synchronizer_U0` `DATA_SIZE` from `2` to `3`. |
| **2** | `SB_TX_TOP.sv` | Parameter & Port Alignment | Removed obsolete `.FIFO_DEPTH` parameter and `.UIE` port from `FIFO_U0` (`FIFO_SBTX`) instantiation; explicitly parameterized `Credits_Handler_U0` (`CNT_WIDTH = 4`). |
| **3** | `Decoder_SBTX.sv`, `SB_TX_TOP.sv` | Interface & State Encoding | Widened `Decoder_SBTX.state` from 2-bit `States` to 3-bit `LTSM_state` (`ACTIVE` vs. non-`ACTIVE`) and wired 3-bit `State` directly in `SB_TX_TOP.sv`. |
| **4** | `SB_TX_TOP.sv`, `Credits_Handler_SBTX.sv` | CDC Safety & Area Optimization | Combined `o_D2D_PHY_Marker & ~o_Data_Marker & ~o_Comp_Marker` into a single 1-bit `fifo_crd_sb` pulse in `SBCLK` before crossing CDC via one `Pulse_synchronizer_sf_SBTX`, replacing 3 separate synchronizers and simplifying `Credits_Handler_SBTX` to a single `fifo_crd` input. |

---

## Edit 1 — 3-Bit `State` / `OPCODE` Bus & `Gray_Synchronizer_SBTX` Alignment

- **File:** [SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv) ([L20](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L20), [L133](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L133), [L340](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L340))

### Root Cause
After updating `TX_FSM_SBTX` to accept the 3-bit `Universal_pkg::LTSM_state` `OPCODE` (so `RESET` and `SBINIT` are distinct encodings), `SB_TX_TOP.sv` still declared `State` and `OPCODE` as 2-bit signals (`logic [1:0]`) and instantiated `Gray_Synchronizer_U0` with `#(.DATA_SIZE(2))`. This caused a port width mismatch into `TX_FSM_U0.OPCODE` and truncated the MSB of the 3-bit `LTSM_state` across the `LCLK` → `SBCLK` CDC boundary.

### Fix
1. Widened `State` and `OPCODE` in `SB_TX_TOP.sv` from `[1:0]` to `[2:0]`.
2. Updated `Gray_Synchronizer_U0` from `#(.DATA_SIZE(2))` to `#(.DATA_SIZE(3))` so all 3 bits of `State` synchronize cleanly to `OPCODE`.

```systemverilog
// Before
logic [1:0] State;
logic [1:0] OPCODE;
Gray_Synchronizer_SBTX #(.DATA_SIZE(2)) Gray_Synchronizer_U0 (...);

// After
logic [2:0] State;
logic [2:0] OPCODE;
Gray_Synchronizer_SBTX #(.DATA_SIZE(3)) Gray_Synchronizer_U0 (...);
```

---

## Edit 2 — `FIFO_SBTX` & `Credits_Handler_SBTX` Instantiation Alignment

- **File:** [SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv) ([L174-L194](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L174-L194), [L262](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L262))

### Root Cause
- The verified `FIFO_SBTX` RTL replaced the single shared FIFO array with 3 dedicated internal `FIFO_SBTX_Memory` instances, removing the `FIFO_DEPTH` parameter and the `UIE` input port. `SB_TX_TOP.sv` still passed `.FIFO_DEPTH(FIFO_DEPTH)` and `.UIE(UIE)` to `FIFO_U0`, causing elaboration errors.
- `Credits_Handler_SBTX` added `parameter int CNT_WIDTH = 4` for its credit accumulator.

### Fix
1. Removed `.FIFO_DEPTH(FIFO_DEPTH)` from the parameter list and `.UIE(UIE)` from the port connections of `FIFO_U0`.
2. Explicitly parameterized `Credits_Handler_U0` with `#(.CNT_WIDTH(4))`.

```systemverilog
// Before
FIFO_SBTX #(.FIFO_WIDTH(DATA_WIDTH), .FIFO_DEPTH(FIFO_DEPTH)) FIFO_U0 (
    ...,
    .empty(empty),
    .UIE(UIE),
    .rd_ack(rd_ack)
);
Credits_Handler_SBTX Credits_Handler_U0 (...);

// After
FIFO_SBTX #(.FIFO_WIDTH(DATA_WIDTH)) FIFO_U0 (
    ...,
    .empty(empty),
    .rd_ack(rd_ack)
);
Credits_Handler_SBTX #(.CNT_WIDTH(4)) Credits_Handler_U0 (...);
```

---

## Edit 3 — 3-Bit `LTSM_state` Input for `Decoder_SBTX`

- **Files:** [Decoder_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Decoder_SBTX.sv) ([L16](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Decoder_SBTX.sv#L16), [L170-L172](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Decoder_SBTX.sv#L170-L172), [L229-L235](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Decoder_SBTX.sv#L229-L235)), [SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv) ([L201](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L201))

### Root Cause
`Decoder_SBTX` previously took a 2-bit `input logic [1:0] state` and compared against the legacy 2-bit `States` enum (`RESET_SBINIT = 2'b10`, `active = 2'b00`, `Other_State = 2'b01`). Once `SB_TX_TOP.sv` adopted the 3-bit `Universal_pkg::LTSM_state` (`RESET = 3'b000` ... `ACTIVE = 3'b101` ... `TRAINERROR = 3'b111`), connecting 3-bit `State` directly to a 2-bit port would truncate `RESET (3'b000)` to `2'b00` (erroneously matching `active`).

### Fix
1. Widened `Decoder_SBTX.state` from `input logic [1:0] state` to `input logic [2:0] state`.
2. Replaced `state == RESET_SBINIT || state == Other_State` with `state != ACTIVE`, and `state == active & ~Progress_Stop` with `state == ACTIVE & ~Progress_Stop` in both the `IDLE` next-state logic and `IDLE` `RD_EN` output logic.
3. Wired the 3-bit `State` bus directly into `Decoder_U0.state` in `SB_TX_TOP.sv`.

```systemverilog
// Before (Decoder_SBTX.sv)
input logic [1:0] state,
...
if (state == RESET_SBINIT || state == Other_State)
    RD_EN = 1'b1;
else if (state == active & ~Progress_Stop)
    RD_EN = 1'b1;

// After (Decoder_SBTX.sv)
input logic [2:0] state,
...
if (state != ACTIVE)
    RD_EN = 1'b1;
else if (state == ACTIVE & ~Progress_Stop)
    RD_EN = 1'b1;
```

---

## Edit 4 — Single-Bit CDC Consolidation for Async FIFO Credit Return (`fifo_crd`)

- **Files:** [SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv) ([L119](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L119), [L261-L290](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv#L261-L290)), [Credits_Handler_SBTX.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Credits_Handler_SBTX.sv) ([L6-L21](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/Credits_Handler_SBTX.sv#L6-L21))

### Root Cause
Previously, `o_Data_Marker`, `o_D2D_PHY_Marker`, and `o_Comp_Marker` (generated synchronously on `SBCLK` when `Async_fifo_U0` is read) crossed into the `LCLK` domain through **three independent** `Pulse_synchronizer_sf_SBTX` instances (`U0`, `U1`, `U2`), and were then combined inside `Credits_Handler_SBTX` via:
```systemverilog
assign fifo_crd = D2D_PHY_Marker & ~Data_Marker & ~Comp_Marker;
```
Synchronizing three correlated bits independently introduces a **multi-bit CDC reconvergence skew hazard**: if `o_D2D_PHY_Marker_AF` resolves 1 `LCLK` cycle earlier or later than `o_Data_Marker_AF` or `o_Comp_Marker_AF`, `Credits_Handler_SBTX` can generate a spurious false credit (for a data header or completion) or drop a legitimate credit. It also consumed two unnecessary pulse synchronizers.

### Fix
1. Computed the combined 1-bit credit condition in the source (`SBCLK`) domain inside `SB_TX_TOP.sv`:
   ```systemverilog
   assign fifo_crd_sb = o_D2D_PHY_Marker & ~o_Data_Marker & ~o_Comp_Marker;
   ```
2. Replaced the three pulse synchronizers (`U0`, `U1`, `U2`) with a single `Pulse_synchronizer_sf_U0` synchronizing `fifo_crd_sb` → `fifo_crd_sync`.
3. Simplified `Credits_Handler_SBTX` by replacing the three marker inputs (`D2D_PHY_Marker`, `Data_Marker`, `Comp_Marker`) and internal `assign fifo_crd = ...` with a single `input logic fifo_crd` port connected directly to `fifo_crd_sync`.
