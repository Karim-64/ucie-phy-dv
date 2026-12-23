# SB_TX_Top — UVM Code Structure & RTL Architecture Context

> **Purpose:** Single, compact, Graphify-indexed engineering reference synthesized from [SB_TX_Top_UVM_Architecture.drawio](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Architecture.drawio), the local Graphify AST knowledge graph (`graphify-out/graph.json`), and authoritative `SB_TX_Top` docs.
> Use this file (or query its sections via `graphify` MCP `get_section` / `query_graph`) instead of re-parsing the `.drawio` XML or scanning raw RTL/thesis files.

---

## 1. Authoritative Architecture Summary & Doc Deltas

This context reflects the **latest** [SB_TX_Top_UVM_Architecture.drawio](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_UVM_Architecture.drawio) topology (superseding earlier draft names in prose docs):

1. **Single-Clock Top-Level Agent Split:** The older prose `ctrl_sbinit_agent` is cleanly split into two single-clock ACTIVE agents:
   - `ctrl_mod_agent` (`LCLK`, `sbtx_ctrl_mod_if` + `sbtx_comp_if` + `sbtx_rdi_sts_if`)
   - `sbrx_sbinit_agent` (`SBCLK`, `sbtx_sbrx_if`)
2. **Direct Reuse of Reactive IP Agents:** Instead of building a separate `uirb_slave_agent`, the architecture directly reuses:
   - `Decoder_SBTX_environment.uirb_agt` (`Decoder_SBTX_uirb_agent`, REACTIVE, on `Decoder_SBTX_uirb_if`)
   - `Priority_Encoder_SBTX_env.PHY_agent` (`pe_sbtx_PHY_agent`, REACTIVE, on `pe_sbtx_in_if`)
   - `WR_Control_SBTX_env.WR_Control_agent` (`wr_control_sbtx_agent`, ACTIVE, on `wr_control_sbtx_if`)
3. **Phased Bring-Up (`C12`):** Gate creation/connection of the passive white-box IP checking paths (`FIFO_SBTX_env`, passive `Decoder_SBTX_environment` agents/scb/cov, passive `Priority_Encoder_SBTX_env` agents/scb/cov, and `TX_FSM_SBTX_env` + its 3 helper passive agents & TLM assemblers) with `sbtx_top_env_cfg.enable_ip_envs` (default `0` in Milestone M1–M4, `1` in M5). Active/reactive boundary agents (`WR_Control_agent`, `uirb_agt`, `PHY_agent`) remain active in both phases.
4. **Integrated RTL Updates (Post-Thesis v2.0):** Per [SB_TX_Top_Functional_Edits.md](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/docs/SB_TX_Top_Functional_Edits.md):
   - `State` and `OPCODE` are **3-bit `Universal_pkg::LTSM_state`** (`[2:0]`, NOT legacy 2-bit), synchronized via `Gray_Synchronizer_SBTX #(.DATA_SIZE(3))`.
   - `Decoder_SBTX.state` is 3-bit (`state == ACTIVE` vs `state != ACTIVE`).
   - `FIFO_SBTX` uses 3 internal `FIFO_SBTX_Memory` instances (no `FIFO_DEPTH` parameter, no `UIE` input port).
   - `Credits_Handler_SBTX #(.CNT_WIDTH(4))` receives a **single consolidated 1-bit `fifo_crd`** pulse synchronized from `SBCLK` (`fifo_crd_sb = o_D2D_PHY_Marker & ~o_Data_Marker & ~o_Comp_Marker`) via one `Pulse_synchronizer_sf_SBTX`.
5. **Compile-Time Package Hazard (Detected via Graphify):** Three reused IP folders (`wr_control_sbtx`, `fifo_sbtx`, `decoder_sbtx`) each contain `packages/packets_pkg.sv` defining `package packets_pkg`. **`compile.f` must compile only ONE canonical `packets_pkg.sv`** (reconciled superset) before the IP packages to avoid QuestaSim duplicate-package compilation errors.

---

## 2. SB_TX_Top RTL Architecture (Graphify-Extracted)

### 2.1 RTL Module Hierarchy (`rtl/sb/tx/`)

Top module: **`SB_TX_Top`** ([rtl/sb/tx/SB_TX_TOP.sv](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/rtl/sb/tx/SB_TX_TOP.sv), instantiated by `SB_TOP` in `rtl/sb/sb_top/SB_TOP.sv:L20`).
Imports `Universal_pkg` (`rtl/pkg/Universal_pkg.sv`).

| Clock Domain | RTL Instance(s) in `SB_TX_Top` | Module Name | Source File | Sub-Instances / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **LCLK** | `WR_Control_U0` | `WR_Control_SBTX` | `rtl/sb/tx/WR_Control_SBTX.sv` | RDI 32b→64b packer, control/data parity check (`UIE`), generates 5-bit `Mess_Info` (`Data`, `Comp`, `Req/Resp`, etc.). |
| **LCLK** | `FIFO_U0` | `FIFO_SBTX` | `rtl/sb/tx/FIFO_SBTX.sv` | Instantiates `FIFO_SBTX_Memory` (`rtl/sb/tx/FIFO_SBTX_Memory.sv`) ×3 priority queues; depth 64; prioritizes Req/Resp ahead of RARs; atomic header+data reads. |
| **LCLK** | `Decoder_U0` | `Decoder_SBTX` | `rtl/sb/tx/Decoder_SBTX.sv` | Type-abstracted FSM (`IDLE`, `UR_Header/Data`, `D2D_Header/Data`, `Wait Resp & send comp`, `Async. FIFO Write`); contains `Format_Comp()`. Takes 3-bit `LTSM_state` + `Progress_Stop`. |
| **LCLK** | `demux_U0` | `demux_SBTX` | `rtl/sb/tx/Demux_SBTX.sv` | Routes `Decoder_U0.Output_Mess[63:0]` by `Sel[1:0]` → `D2D_Data` (to PE), `UIRB_Data` (to UIRB), or `Comp_Mess` (to SBRX/RDI, `comp_msg_vld = Sel[1]`). |
| **LCLK** | `Priority_Encoder_U0` | `Priority_Encoder_SBTX` | `rtl/sb/tx/Priority_Encoder_SBTX.sv` | Arbitrates Controller (`PHY`) vs Decoder (`D2D`) writes into `Async_fifo_U0`; 2-cycle `Priority_Lock` for data-carrying packets; resend protocol (`PHY_Resend_Req`, `D2D_Resend_Req`). **Known RTL risk C4** at L53–L61. |
| **LCLK** | `Credits_Handler_U0` | `Credits_Handler_SBTX` | `rtl/sb/tx/Credits_Handler_SBTX.sv` | `#(.CNT_WIDTH(4))`. Accumulates credit returns from `UR_Credit`, `Sel[1]` (`comp_vld`), `UIE`, and synchronized `fifo_crd`; drives `pl_cfg_crd` (1 pulse per D2D credit; excludes PHY & completions). |
| **CDC Bridge** | `Async_fifo_U0` | `Async_fifo_SBTX` | `rtl/sb/tx/Async_FIFO_SBTX.sv` | Instantiates `fifo_mem_SBTX`, `fifo_wr_SBTX`, `fifo_rd_SBTX`, `BIT_SYNC_SBTX` (`rtl/sb/tx/{fifo_mem,fifo_WR,fifo_RD,BIT_SYNC}_SBTX.sv`). Carries 64b message + `Data_Marker`, `D2D_PHY_Marker`, `Comp_Marker` from `LCLK` → `SBCLK`. |
| **CDC (`L→S`)** | `Level_Sync_U0` | `Level_Sync_SBTX` | `rtl/sb/tx/Level_Sync_SBTX.sv` | Synchronizes `Send_Pattern` (`LCLK` → `SBCLK`). |
| **CDC (`L→S`)** | `Gray_Synchronizer_U0` | `Gray_Synchronizer_SBTX` | `rtl/sb/tx/Gray_Synchronizer_SBTX.sv` | `#(.DATA_SIZE(3))`. Synchronizes 3-bit `State` (`LCLK`) → `OPCODE` (`SBCLK`). |
| **CDC (`S→L`)** | `Pulse_Sync_U0`, `U3`, `U4` | `Pulse_synchronizer_sf_SBTX` | `rtl/sb/tx/Pulse_Syncsf_SBTX.sv` | Synchronizes `SBCLK` pulses → `LCLK`: `fifo_crd_sb → fifo_crd_sync` (`U0`), `Ser_Done` & `Pattern_Cycle_Done` (`U3`, `U4`). *(Note: `Pulse_Synchfs_SBTX.sv` is also in `rtl/sb/tx/`.)* |
| **SBCLK** | `TX_FSM_U0` | `TX_FSM_SBTX` | `rtl/sb/tx/FSM_SBTX.sv` | 5-state Mealy FSM (`IDLE`, `Pattern_Operational`, `Pattern_Off`, `Pattern_Detected`, `Serialize`). Controls SBINIT 1 ms × 8 pattern bursts, 4× post-detect tail, `SBINIT_out_of_Reset` loop, FIFO serialization, and `Ser_Done` (latched `fifo_frame_reg`). |
| **SBCLK** | `Timer_1ms_U0` | `Timer_ms_SBTX` | `rtl/sb/tx/Timer_ms_SBTX.sv` | 1 ms on/off SBINIT burst window timer (`Start_1ms` → `Alarm_1ms`, `patt_alarm`). |
| **SBCLK** | `Timer_64_U0`, `Timer_32_U0` | `Timer_SBTX` | `rtl/sb/tx/Timer_SBTX.sv` | Non-PMO 64-UI active + 32-UI idle spacing timers (`alarm_64` triggers `start_32` → `alarm_32`). |
| **SBCLK** | `Pattern_Generator_U0` | `Pattern_Generator_SBTX` | `rtl/sb/tx/Pattern_Generator_SBTX.sv` | Alternating `1,0,1,0...` toggle generator (`64'h5555_5555_5555_5555` LSB-first). |
| **SBCLK** | `MUX_U1`, `MUX_U0` | `MUX_SBTX` | `rtl/sb/tx/MUX_SBTX.sv` | `MUX_U1` (`Out_Reset` / `Send_Pattern` selects `Async_fifo` data vs `SBINIT_out_of_Reset`); `MUX_U0` (`Patt_Gen_En` selects `Pattern` vs `Serialized_Data` → `SBTX_DATA`). |
| **SBCLK** | `Serializer_64_U0` | `Serializer_64_SBTX` | `rtl/sb/tx/Serializer_SBTX.sv` | 64-bit right-shift serializer on `posedge SBCLK`, **LSB-first (`shift_reg[0]`)**, loaded on `FIFO_RD | Out_Reset`. |
| **SBCLK** | `Clk_Gate_U0` | `Clk_Gate_SBTX` | `rtl/sb/tx/Clk_Gate_SBTX.sv` | Gates `SBCLK` with `Patt_Gen_En | Ser_En` (`Enable | Load`) → glitch-free `SBTX_CLK` toggling only during 64 active UIs. |

### 2.2 End-to-End RTL Datapath & Control Flow

```text
[LCLK Domain]
  RDI (lp_cfg[31:0], lp_cfg_vld)
    ──► WR_Control_U0 (2/4-phase pack + parity → UIE)
    ──► FIFO_U0 (3-class priority Sync FIFO, depth 64)
    ──► Decoder_U0 (3-bit LTSM_state, Progress_Stop, UIRB handshake, UR on non-ACTIVE)
    ──► demux_U0 (Sel[1:0])
          ├──► UIRB_Data[63:0] + UIRB_{RD_EN,WR_EN,Addr,BE}  ◄──► UIRB (UIRB_Done, UIRB_Resp)
          ├──► Comp_Mess[63:0] + Comp_vld (Sel[1])           ──► SBRX / RDI Completion
          └──► D2D_Data[63:0] + D2D_{En,Data_Marker,Comp_Marker}
                 │
  Controller ────┼──► Priority_Encoder_U0 (2-cycle Priority_Lock, PHY_Resend_Req / D2D_Resend_Req)
  (Encoder_Mess, │      ──► Async_fifo_U0 (LCLK → SBCLK, 64b + Data/D2D_PHY/Comp markers)
   Valid, Marker)│
                 │
  Credits_Handler_U0 ◄── {UR_Credit, Sel[1], UIE, Pulse_Sync_U0(fifo_crd_sb)} ──► pl_cfg_crd

[CDC Synchronizers]
  State[2:0]   ──► Gray_Synchronizer_U0 (3b) ──► OPCODE[2:0] (SBCLK)
  Send_Pattern ──► Level_Sync_U0             ──► Send_Pattern_sync (SBCLK)
  fifo_crd_sb  ──► Pulse_Sync_U0 (S→L)       ──► Credits_Handler_U0
  Ser_Done / Pattern_Cycle_Done ──► Pulse_Sync_U3..U4 (S→L) ──► Controller / SBRX

[SBCLK Domain]
  TX_FSM_U0 ◄──► {Timer_1ms_U0, Timer_64_U0, Timer_32_U0, Async_fifo_U0(empty, Data_Marker), Pattern_Detected}
    ├──► Pattern_Generator_U0 (1010...)  ─┐
    ├──► MUX_U1 → Serializer_64_U0 (LSB) ─┴─► MUX_U0 ──► SBTX_DATA (64 active + 32 idle UI = 96 SBCLK/word)
    └──► Clk_Gate_U0 (Patt_Gen_En|Ser_En) ──────────────► SBTX_CLK
```

### 2.3 Top-Level DUT Port Groups & Domains

| Interface Group | Clock Domain | Inputs to `SB_TX_Top` | Outputs from `SB_TX_Top` |
| :--- | :---: | :--- | :--- |
| **Clocks & Resets** | Both | `LCLK`, `RST_n`, `SBCLK`, `SB_RST_n` | — |
| **RDI Config** | `LCLK` | `lp_cfg[31:0]`, `lp_cfg_vld` | `pl_cfg_crd` |
| **Controller Mode/Status** | `LCLK` | `State[2:0]`, `Send_Pattern`, `Progress_Stop` | `UIE`, `Ser_Done` |
| **Controller PHY Msg** | `LCLK` | `Encoder_Mess[63:0]`, `Encoder_Mess_Valid`, `PHY_Data_Marker` | `PHY_Resend_Req` |
| **UIRB Config Space** | `LCLK` | `UIRB_Done`, `UIRB_Resp[63:0]` | `UIRB_RD_EN`, `UIRB_WR_EN`, `UIRB_Addr[23:0]`, `UIRB_Data[63:0]`, `UIRB_BE[7:0]` |
| **SBRX Completion** | `LCLK` | — | `Comp_vld`, `Comp_Mess[63:0]` |
| **SBRX SBINIT** | `SBCLK` | `Pattern_Detected` | `Pattern_Cycle_Done` *(+ LCLK-synced pulse if exposed)* |
| **UCIe Sideband Link** | `SBCLK`/`SBTX_CLK` | — | `SBTX_CLK`, `SBTX_DATA` |

---

## 3. UVM Testbench Hierarchy (Mapped from `.drawio`)

```text
tb_top
├── 11 Virtual Interfaces + bind hooks + Clock/Reset Generators (single-owner RST_n/SB_RST_n)
├── SB_TX_Top (DUT)
├── sbtx_internal_sva (bound to DUT) + sbtx_top_sva
└── sbtx_top_base_test (uvm_test)
    ├── sbtx_top_vseq (virtual sequence, starts on sbtx_top_vseqr)
    └── sbtx_top_env (uvm_env)
        ├── sbtx_top_vseqr (5 sub-sequencer handles)
        ├── sbtx_top_scoreboard (multi-head OOO SB + dual exp/act queues + per-signal status queues)
        ├── sbtx_top_coverage (multi-stream functional coverage for F01–F30)
        │
        ├── [Reused IP Env 1] WR_Control_SBTX_env (wr_control_sbtx_environment)
        │   ├── wr_ctrl_sb (wr_control_sbtx_scoreboard)        [enable_ip_envs]
        │   ├── wr_ctrl_sub (wr_control_sbtx_subscriber)       [enable_ip_envs]
        │   └── WR_Control_agent (wr_control_sbtx_agent, ACTIVE — always on)
        │       └── wr_ctrl_seqr, wr_ctrl_drv, wr_ctrl_mon
        │
        ├── [Reused IP Env 2] FIFO_SBTX_env (FIFO_SBTX_environment) [enable_ip_envs]
        │   ├── fifo_sbtx_sb (FIFO_SBTX_scoreboard)
        │   ├── fifo_sbtx_sub (FIFO_SBTX_subscriber)
        │   ├── fifo_tlm_assembler (NEW: merges wr_ctrl_mon + dec_fifo_mon + fifo_sbtx_mon)
        │   └── FIFO_U0_agent (FIFO_SBTX_agent, PASSIVE): fifo_sbtx_mon
        │
        ├── [Reused IP Env 3] Decoder_SBTX_environment
        │   ├── Decoder_SBTX_scoreboard                        [enable_ip_envs]
        │   ├── Decoder_SBTX_coverage                          [enable_ip_envs]
        │   ├── uirb_agt (Decoder_SBTX_uirb_agent, REACTIVE — always on)
        │   │   └── uirb_seqr, uirb_drv, uirb_mon
        │   ├── control_agt (Decoder_SBTX_control_agent, PASSIVE) [enable_ip_envs]
        │   ├── fifo_agt    (Decoder_SBTX_fifo_agent,    PASSIVE) [enable_ip_envs]
        │   ├── pe_agt      (Decoder_SBTX_pe_agent,      PASSIVE) [enable_ip_envs]
        │   └── demux_agt   (Decoder_SBTX_demux_agent,   PASSIVE — always on for reactive uirb_seqr & top_scb)
        │
        ├── [Reused IP Env 4] Priority_Encoder_SBTX_env (pe_sbtx_environment)
        │   ├── pe_sbtx_sb  (pe_sbtx_scoreboard)               [enable_ip_envs]
        │   ├── pe_sbtx_cov (pe_sbtx_coverage)                 [enable_ip_envs]
        │   ├── demux_tlm_adapter (NEW: Decoder demux_item → pe_sbtx_D2D_item) [enable_ip_envs]
        │   ├── PHY_agent (pe_sbtx_PHY_agent, REACTIVE — always on): phy_enc_seqr, phy_drv, phy_mon
        │   ├── FIFO_agt  (pe_sbtx_FIFO_agent, PASSIVE)        [enable_ip_envs]
        │   └── D2D_agt   (pe_sbtx_D2D_agent,  PASSIVE)        [enable_ip_envs]
        │
        ├── [Reused IP Env 5] TX_FSM_SBTX_env (fsm_sbtx_environment) [enable_ip_envs]
        │   ├── tx_fsm_sb  (fsm_sbtx_scoreboard)
        │   ├── tx_fsm_sub (fsm_sbtx_subscriber)
        │   ├── fsm_tlm_assembler (NEW: merges tx_fsm + cdc_sync + afifo_rd + timers + ctrl/sbrx seqrs)
        │   ├── TX_FSM_agt    (fsm_sbtx_agent, PASSIVE): tx_fsm_mon
        │   ├── CDC_Sync_agt  (NEW, PASSIVE): cdc_sync_out_mon
        │   ├── AsyncFIFO_agt (NEW, PASSIVE): afifo_rd_out_mon
        │   └── Timers_agt    (NEW, PASSIVE): timers_out_mon
        │
        ├── [New Top Agent 1] ctrl_mod_agent (ACTIVE, LCLK)
        │   └── ctrl_mod_seqr, ctrl_mod_drv, top_status_out_mon
        ├── [New Top Agent 2] sbrx_sbinit_agent (ACTIVE, SBCLK)
        │   └── sbrx_sbinit_seqr, sbrx_sbinit_drv, sbrx_sbinit_mon
        └── [New Top Agent 3] sb_serial_agent (PASSIVE, SBCLK/SBTX_CLK)
            └── sb_serial_monitor (LSB-first 64b deserializer + 64+32 UI check)
```

---

## 4. Reused IP Component Inventory (Exact Repo Class & File Map)

Extracted from `graphify-out/graph.json` — keep these IP agents **untouched** (`C2`):

| Diagram Name | Repo IP Directory (`verification/SB_TX/ip_level/...`) | Package | Environment Class | Key Agent / SeqItem / Config Classes | Interfaces |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `WR_Control_SBTX_env` | `wr_control_sbtx/` | `wr_control_sbtx_pkg` *(imports `packets_pkg`)* | `wr_control_sbtx_environment` | `wr_control_sbtx_agent`, `wr_control_sbtx_{sequencer,driver,monitor,scoreboard,subscriber}`, `wr_control_sbtx_sequence_item`, `wr_control_sbtx_{env,agt,drv_mon}_cfg_obj` | `wr_control_sbtx_if` |
| `FIFO_SBTX_env` | `fifo_sbtx/` | `fifo_sbtx_pkg` *(imports `packets_pkg`, `Universal_pkg`)* | `FIFO_SBTX_environment` | `FIFO_SBTX_agent`, `FIFO_SBTX_{monitor,scoreboard,subscriber,sequence_item}`, `FIFO_SBTX_{env,agt,drv_mon}_cfg_obj`, `SBTX_fifo_status` | `fifo_sbtx_if` |
| `Decoder_SBTX_environment` | `decoder_sbtx/` | `Decoder_SBTX_pkg` *(imports `packets_pkg`, `Universal_pkg`)* | `Decoder_SBTX_environment` | `Decoder_SBTX_{uirb,control,fifo,pe,demux}_agent` (+ `_{sequencer,driver,monitor,sequence_item,agt_cfg_obj,drv_mon_cfg_obj}`), `Decoder_SBTX_{scoreboard,coverage,vseqr,env_cfg_obj}` | `Decoder_SBTX_{uirb,control,fifo,pe,demux}_if` |
| `Priority_Encoder_SBTX_env` | `Priority_Encoder_SBTX/` | `pe_sbtx_pkg` | `pe_sbtx_environment` | `pe_sbtx_{PHY,D2D,FIFO}_agent` (+ `_{sequencer,driver,monitor,sequence_item,agt_cfg_obj,drv_mon_cfg_obj}`), `pe_sbtx_{scoreboard,coverage,vseqr,env_cfg_obj}` | `pe_sbtx_if`, `pe_sbtx_in_if`, `pe_sbtx_out_if` |
| `TX_FSM_SBTX_env` | `fsm_sbtx/` | `fsm_sbtx_pkg` | `fsm_sbtx_environment` | `fsm_sbtx_agent`, `fsm_sbtx_{monitor,scoreboard,subscriber,sequence_item}`, `fsm_sbtx_{env,agt,drv_mon}_cfg_obj` | `fsm_sbtx_if` |

---

## 5. Virtual Interfaces & `tb_top` Wiring Map (11 Interfaces)

| # | Interface Name | Clock Domain | Owner / Mode | Signals / Binding Role |
| :---: | :--- | :---: | :--- | :--- |
| 1 | `sbtx_rst_if` | Async (`LCLK`/`SBCLK`) | **Single Reset Owner (`C1`)** | Drives `RST_n` and `SB_RST_n` into `SB_TX_Top` and all monitors. Isolate `wr_control_sbtx_if.RST_n` and `pe_sbtx_in_if.rst_n` driver outputs on dummy wires! |
| 2 | `wr_control_sbtx_if` | `LCLK` | Reused (`WR_Control_agent` ACTIVE) | `lp_cfg[31:0]`, `lp_cfg_vld`, + internal taps for `WR_Control_U0` outputs (`Interface_Mess`, `WR_EN`, `Mess_Info`, `UIE`). |
| 3 | `sbtx_ctrl_mod_if` | `LCLK` | New (`ctrl_mod_agent` ACTIVE) | `State[2:0]`, `Send_Pattern`, `Progress_Stop`. |
| 4 | `Decoder_SBTX_uirb_if` | `LCLK` | Reused (`Decoder.uirb_agt` REACTIVE) | `UIRB_RD_EN`, `UIRB_WR_EN`, `UIRB_Addr[23:0]`, `UIRB_BE[7:0]`, `UIRB_Done`, `UIRB_Resp[63:0]`. |
| 5 | `pe_sbtx_in_if` | `LCLK` | Reused (`PE.PHY_agent` REACTIVE) | `Encoder_Mess[63:0]`, `Encoder_Mess_Valid`, `PHY_Data_Marker`, `PHY_Resend_Req`. |
| 6 | `sbtx_comp_if` | `LCLK` | New (PASSIVE → `top_status_out_mon`) | `Comp_vld`, `Comp_Mess[63:0]`. |
| 7 | `sbtx_rdi_sts_if` | `LCLK` | New (PASSIVE → `top_status_out_mon`) | `pl_cfg_crd`, `UIE`, `Ser_Done`, `PHY_Resend_Req` (pulse/edge-filtered per `C7`). |
| 8 | `LCLK Passive Bind IFs` | `LCLK` | Passive `bind` (`enable_ip_envs`) | `fifo_sbtx_if`, `Decoder_SBTX_{control,fifo,pe,demux}_if` (`demux_if` always bound for reactive UIRB/top_scb), `pe_sbtx_out_if` / D2D passive IF. |
| 9 | `SBCLK Passive Bind IFs` | `SBCLK` | Passive `bind` (`enable_ip_envs`) | `fsm_sbtx_if` + passive bind IFs for `CDC_Sync_agt` (`Level_Sync_U0`, `Gray_Synchronizer_U0`, `Pulse_Sync_U0/U3/U4`), `AsyncFIFO_agt` (`Async_fifo_U0` RD side), `Timers_agt` (`Timer_1ms_U0`, `Timer_64_U0`, `Timer_32_U0`). |
| 10 | `sbtx_sbrx_if` | `SBCLK` | New (`sbrx_sbinit_agent` ACTIVE) | `Pattern_Detected` (driven), `Pattern_Cycle_Done` (monitored). |
| 11 | `sbtx_serial_if` | `SBCLK`/`SBTX_CLK` | New (`sb_serial_agent` PASSIVE) | `SBTX_CLK`, `SBTX_DATA` (LSB-first 64b capture + 64+32 UI check per `C9`). |

---

## 6. Complete TLM Connectivity Matrix (from `.drawio`)

### 6.1 Virtual Sequencer (`sbtx_top_vseqr`) Handles (Purple Dashed)

- `sbtx_top_vseq` runs on `sbtx_top_vseqr`, which holds 5 sequencer handles:
  1. `wr_ctrl_seqr` (`wr_control_sbtx_sequencer`)
  2. `uirb_seqr` (`Decoder_SBTX_uirb_sequencer`)
  3. `phy_enc_seqr` (`pe_sbtx_PHY_sequencer`)
  4. `ctrl_mod_seqr` (`sbtx_ctrl_mod_sequencer`)
  5. `sbrx_sbinit_seqr` (`sbtx_sbrx_sbinit_sequencer`)

### 6.2 Top Scoreboard (`sbtx_top_scoreboard`) Connections

| Direction | Source Component | Diagram Edge / Color | Payload / Role |
| :---: | :--- | :--- | :--- |
| **Input (Expected)** | `wr_ctrl_seqr.seqr_aport` | `e_wr_seqr_to_top_scb` (Orange) | 32b RDI beats → reassembled internally (`sbtx_in_assembler` / beat-to-packet logic) into 64b/128b D2D packets, parity check (`UIE`), RAR/remote routing. |
| **Input (Expected)** | `ctrl_mod_seqr.seqr_aport` | `e_ctrl_seqr_to_top_scb` (Orange) | `State[2:0]`, `Send_Pattern`, `Progress_Stop`. |
| **Input (Expected)** | `dec_uirb_seqr.seqr_aport` | `e_uirb_seqr_to_top_scb` (Orange) | Reactive `UIRB_Done` + `UIRB_Resp[63:0]` → predicts local RAR completion on `Comp_Mess`. |
| **Input (Expected)** | `pe_phy_seqr.seqr_aport` | `e_phy_seqr_to_top_scb` (Orange) | PHY messages (published **once** after `phy_drv` retry succeeds, per `C3`) → `exp_phy_sb_q`. |
| **Input (Expected)** | `sbrx_sbinit_seqr.seqr_aport` | `e_sbrx_seqr_to_top_scb` (Orange) | `Pattern_Detected` in `SBCLK` → predicts 4× post-detect tail + `Pattern_Cycle_Done` + `SBINIT_out_of_Reset`. |
| **Output (Actual)** | `top_status_out_mon` | `e_ctrl_mon_top_scb` (Pink) | `pl_cfg_crd`, `UIE`, `Ser_Done`, `Comp_vld`/`Comp_Mess`, `negedge RST_n` (`flush_on_reset()`). |
| **Output (Actual)** | `dec_uirb_mon` | `e_uirb_mon_top_scb` (Pink) | `UIRB_RD_EN`, `UIRB_WR_EN`, `UIRB_Addr`, `UIRB_BE` actual local RAR requests. |
| **Output (Actual)** | `dec_demux_mon` | `e_dec_mon_top_scb` (Pink) | `Output_Mess`, `Sel[1:0]` (for `UIRB_Data` / `Comp_Mess` cross-check; reinforced by `C8` SVA). |
| **Output (Actual)** | `sbrx_sbinit_mon` | `e_sbrx_mon_top_scb` (Pink) | `Pattern_Cycle_Done` actual SBCLK handshake status. |
| **Output (Actual)** | `sb_serial_monitor` | `e_ser_to_top_scb` (Pink) | Deserialized LSB-first 64-bit SB link packets & `64'h5555_5555_5555_5555` training patterns + 64+32 UI framing metadata. |

### 6.3 Top Coverage (`sbtx_top_coverage`) Connections

- **From diagram legend:** `sb_serial_monitor` → `sbtx_top_coverage` (`sb_ser_ap`, Purple).
- **Per Constraint `C11`:** Also connect `top_status_out_mon`, `dec_uirb_mon`, `sbrx_sbinit_mon`, and input/control streams (`ctrl_mod_seqr`, `wr_ctrl_seqr`) so non-serialized features (local RARs, `UIE` parity drops, `LTSM_state` transitions, `Progress_Stop`, `pl_cfg_crd`) close 100% functional coverage.

### 6.4 Cross-Environment & Intra-Environment White-Box TLM Connections

| Source | Target | Diagram Edge / Color | Purpose |
| :--- | :--- | :--- | :--- |
| `dec_demux_mon` (`demux_agt.agt_aport`) | `dec_uirb_seqr` (`uirb_agt.demux_agt_aexp`) | `e_dec_demux_uirb_seqr` (Green) | **Reactive UIRB trigger:** delivers `UIRB_Data` / demux activity to reactive UIRB responder sequence (always active). |
| `dec_uirb_mon` | `dec_uirb_seqr` | `e_dec_uirb_mon_seqr` (Teal) | **Reactive UIRB request feedback:** delivers `UIRB_RD_EN`/`WR_EN`/`Addr`/`BE` to `uirb_seqr` (always active). |
| `wr_ctrl_mon` | `fifo_tlm_assembler` | `e_wr_to_fifo_asm` (Blue) | Forward `WR_EN`, `Interface_Mess`, `Mess_Info` into `FIFO_SBTX_env` (`enable_ip_envs`). |
| `dec_fifo_mon` | `fifo_tlm_assembler` | `e_dec_to_fifo_asm` (Orange) | Feedback `RD_EN` from `Decoder_U0` into `FIFO_SBTX_env` (`enable_ip_envs`). |
| `fifo_sbtx_mon` | `fifo_tlm_assembler` → `fifo_sbtx_sb` & `fifo_sbtx_sub` | `e_fifo_mon_asm` / `e_fifo_asm_{scb,sub}` (Teal) | Passive `FIFO_U0` outputs merged with WR/RD inputs (`enable_ip_envs`). |
| `fifo_sbtx_mon` | `Decoder_SBTX_scoreboard` | `MswB3ZVik_pEfXSjJPEm-2` (Blue) | Sync FIFO outputs forwarded to `Decoder_SBTX_scoreboard` (`enable_ip_envs`). |
| `dec_demux_mon` | `demux_tlm_adapter` → `pe_sbtx_sb` | `e_dec_to_pe_demux` (Blue) / `e_pe_demux_scb` (Teal) | Adapts `Decoder_SBTX_demux_sequence_item` into `pe_sbtx_D2D_sequence_item` for `Priority_Encoder_SBTX_env` (`enable_ip_envs`). |
| `tx_fsm_mon` + `cdc_sync_out_mon` + `afifo_rd_out_mon` + `timers_out_mon` + `ctrl_mod_seqr` + `sbrx_sbinit_seqr` | `fsm_tlm_assembler` → `tx_fsm_sb` & `tx_fsm_sub` | `e_*_mon_asm`, `e_ctrl_seqr_fsm_asm`, `e_sbrx_seqr_fsm_asm` | Assembles full `fsm_sbtx_sequence_item` from passive SBCLK monitors + top sequencers (`enable_ip_envs`). |

---

## 7. Proposed Code Directory & File Structure (`verification/SB_TX/top_level/`)

Matches repository `uvm_gen` conventions (`cfg_obj/`, `components/`, `interfaces/`, `packages/`, `sequences/`, `sva/`, `tb/`, `sim/`, `docs/`):

```text
verification/SB_TX/top_level/
├── cfg_obj/
│   ├── sbtx_top_env_cfg.svh                 # enable_ip_envs (default 0), agent modes, drain timeout, CDC ratios
│   ├── sbtx_ctrl_mod_agt_cfg.svh            # is_active + drv_mon_cfg (ctrl_mod_if, comp_if, rdi_sts_if, rst_if)
│   ├── sbtx_sbrx_sbinit_agt_cfg.svh         # is_active + drv_mon_cfg (sbrx_if, rst_if)
│   ├── sbtx_serial_agt_cfg.svh              # UVM_PASSIVE + drv_mon_cfg (serial_if, rst_if)
│   └── sbtx_sbclk_passive_cfgs.svh          # configs for CDC_Sync_agt, AsyncFIFO_agt, Timers_agt (M5)
│
├── interfaces/
│   ├── sbtx_rst_if.sv                       # Single-owner RST_n / SB_RST_n (C1)
│   ├── sbtx_ctrl_mod_if.sv                  # LCLK: State[2:0], Send_Pattern, Progress_Stop
│   ├── sbtx_comp_if.sv                      # LCLK: Comp_vld, Comp_Mess[63:0]
│   ├── sbtx_rdi_sts_if.sv                   # LCLK: pl_cfg_crd, UIE, Ser_Done, PHY_Resend_Req
│   ├── sbtx_sbrx_if.sv                      # SBCLK: Pattern_Detected, Pattern_Cycle_Done
│   ├── sbtx_serial_if.sv                    # SBCLK/SBTX_CLK: SBTX_CLK, SBTX_DATA
│   └── sbtx_sbclk_bind_ifs.sv               # Passive bind IFs for CDC_Sync, AsyncFIFO RD, Timers (M5)
│
├── components/
│   ├── ctrl_mod_agent/
│   │   ├── sbtx_ctrl_mod_agent.svh
│   │   ├── sbtx_ctrl_mod_sequencer.svh      # seqr_aport → top_scb & fsm_tlm_assembler
│   │   ├── sbtx_ctrl_mod_driver.svh         # NBA (<=) on drv_cb; drives State/Send_Pattern/Progress_Stop
│   │   └── sbtx_top_status_out_monitor.svh  # NBA (<=); pulse/edge-filtered status (C7) + negedge RST_n flush (C1)
│   ├── sbrx_sbinit_agent/
│   │   ├── sbtx_sbrx_sbinit_agent.svh
│   │   ├── sbtx_sbrx_sbinit_sequencer.svh   # seqr_aport → top_scb & fsm_tlm_assembler
│   │   ├── sbtx_sbrx_sbinit_driver.svh      # NBA (<=) on SBCLK drv_cb; drives Pattern_Detected
│   │   └── sbtx_sbrx_sbinit_monitor.svh     # NBA (<=); monitors Pattern_Detected & Pattern_Cycle_Done
│   ├── sb_serial_agent/
│   │   ├── sbtx_serial_agent.svh            # UVM_PASSIVE
│   │   └── sbtx_serial_monitor.svh          # LSB-first 64b deserializer + 64+32 UI non-PMO check (C9)
│   ├── passive_sbclk_agents/                # M5 white-box passive agents for TX_FSM_SBTX_env
│   │   ├── sbtx_cdc_sync_agent.svh          # cdc_sync_out_mon
│   │   ├── sbtx_afifo_rd_agent.svh          # afifo_rd_out_mon
│   │   └── sbtx_timers_agent.svh            # timers_out_mon
│   ├── adapters/
│   │   ├── sbtx_in_assembler.svh            # C2: 32b wr_ctrl beats → 64b/128b packet, parity, RAR routing
│   │   ├── sbtx_fifo_tlm_assembler.svh      # M5: merges wr_ctrl_mon + dec_fifo_mon + fifo_sbtx_mon
│   │   ├── sbtx_demux_tlm_adapter.svh       # M5: Decoder_SBTX_demux_item → pe_sbtx_D2D_item
│   │   └── sbtx_fsm_tlm_assembler.svh       # M5: merges tx_fsm + cdc + afifo + timers + ctrl/sbrx seqrs
│   ├── sbtx_top_vseqr.svh                   # Handles to wr_ctrl, uirb, phy_enc, ctrl_mod, sbrx_sbinit seqrs
│   ├── sbtx_top_scoreboard.svh              # C5 multi-head OOO, C6 dual exp/act, C7 per-signal queues, C10 drain
│   ├── sbtx_top_coverage.svh                # C11 multi-stream covergroups mapped to F01–F30
│   ├── sbtx_top_env.svh                     # Instantiates & connects top agents + 5 reused IP envs (C12 gated)
│   └── tests/
│       ├── sbtx_top_base_test.svh           # Configures vifs, enable_ip_envs, runs vseq, calls wait_for_drain() (C10)
│       └── sbtx_top_*_test.svh              # F01–F30 directed & CR tests (M2–M6)
│
├── sequences/
│   ├── items/
│   │   ├── sbtx_ctrl_mod_seq_item.svh
│   │   ├── sbtx_top_status_seq_item.svh
│   │   ├── sbtx_sbrx_sbinit_seq_item.svh
│   │   ├── sbtx_serial_seq_item.svh
│   │   └── sbtx_d2d_packet_item.svh         # Packet-level abstraction for vseq & sbtx_in_assembler
│   ├── sbtx_d2d_pkt_to_beat_seq.svh         # C2: splits 64b/128b packet into 2/4 wr_control_sbtx_sequence_item beats
│   ├── sbtx_uirb_reactive_seq.svh           # Runs on dec_uirb_seqr; random-latency UIRB_done + UIRB_response
│   ├── sbtx_phy_msg_seq.svh                 # Runs on phy_enc_seqr (relies on phy_drv C3 retry loop)
│   ├── sbtx_ctrl_mod_seq.svh                # State/Send_Pattern/Progress_Stop transitions
│   ├── sbtx_sbrx_sbinit_seq.svh             # Pattern_Detected timing & corner sequences
│   └── sbtx_top_vseq.svh                    # Base + feature virtual sequences coordinating all 5 sequencers
│
├── sva/
│   ├── sbtx_top_sva.sv                      # External protocol & timing SVAs (64+32 UI, credits, UIRB, SBINIT)
│   └── sbtx_internal_sva.sv                 # White-box SVAs incl. C4 Priority_Lock check & C8 comp_msg check
│
├── packages/
│   └── sbtx_top_pkg.sv                      # Imports uvm_pkg, Universal_pkg, canonical packets_pkg, 5 IP pkgs; includes top files
│
├── tb/
│   └── tb_top.sv                            # LCLK/SBCLK gens, single-owner RST_n (C1), DUT, 11 IFs, SVA binds, config_db, run_test()
│
└── sim/
    ├── compile.f                            # Ordered RTL + canonical packets_pkg + 5 IP pkgs + top_pkg + tb_top
    ├── run.do                               # QuestaSim vlib/vlog/vopt/vsim script
    └── regress_list.json                    # Integration with scripts/uvm_regression_runner/regress.py
```

---

## 8. Non-Negotiable Engineering Rules Checklist (Quick Reference)

- **C1 (Reset):** Only `sbtx_rst_if` drives `DUT.RST_n`/`SB_RST_n`. Tie `wr_control_sbtx_if.RST_n` and `pe_sbtx_in_if.rst_n` driver outputs to dummy wires. Flush scoreboard on `negedge RST_n`.
- **C2 (Beat vs Packet):** Do not modify `WR_Control_agent`; bridge via `sbtx_d2d_pkt_to_beat_seq` + `sbtx_in_assembler`.
- **C3 / C4 (`PHY_Resend_Req`):** Retry inside `phy_drv` before `item_done()` so `phy_enc_seqr.seqr_aport` fires once. Watch `Priority_Encoder_SBTX.sv:L53-L61` (`BOTH_ACTIVE` during `Priority_Lock == 1`) with an explicit SVA.
- **C5 / C6 / C7 (Scoreboard):** Keep 3 SB expected queues (`exp_phy_sb_q`, `exp_d2d_sb_q`, `exp_sbinit_q`) with head-only matching; keep dual `exp_*_q`/`act_*_q` calling `try_match()` on both sides; keep per-signal status queues with pulse/edge filtering + `ser_done` empty-queue invariant.
- **C8 / C9 / C10 (Outputs & Drain):** Add `comp_msg` SVA across `demux_U0`; verify LSB-first bit 0 & bit 63 (`64'h5555_5555_5555_5555`) on `SBTX_CLK`/`SBTX_DATA`; call `top_scb.wait_for_drain()` before dropping objections (`96 SBCLK`/word).
- **Repo UVM Style:** Always use NBA (`<=`) in drivers/monitors (`mon_cb`/`drv_cb`), publish driven items via `p_sequencer.seqr_aport.write(req)`, and fetch `vif` via `uvm_config_db` (never attach `vif` directly to sequencers).

---

## 9. Current Implementation Checkpoint & Remaining Work

> **Last Updated:** 2026-12-23 on branch `KMA/top-level/sb-tx`
> Query this section via Graphify (`get_section "9. Current Implementation Checkpoint & Remaining Work"`) to resume immediately without scanning raw files.

### 9.1 Completed (Where We Left Off)

- **Graphify Context Indexed:** `graphify-out/graph.json` indexes all `rtl/sb/tx/`, `ip_level/`, `docs/`, and `verification/SB_TX/top_level/sbtx_top/` files.
- **`uvm_gen` Multi-Agent Spec & Generation:**
  - Created and validated [sbtx_top_spec.xml](file:///d:/University/Digital_Verification/UCIe_GP/git/ucie-phy-dv/verification/SB_TX/top_level/sbtx_top_spec.xml) for the **3 new boundary agents** (`ctrl_mod`, `sbrx_sbinit`, `sb_serial`), dual clocks (`LCLK` period `4`, `SBCLK` period `10`), and `SB_TX_Top` parameters (`NC=32`, `FIFO_DEPTH=64`, `DATA_WIDTH=64`).
  - Generated 40 base scaffold files under `verification/SB_TX/top_level/sbtx_top/`.
  - Renamed `sbtx_top_sbrx_sbinit_if` → `sbtx_top_sbrx_if` (`sbrx_if`) across all generated files and `sbtx_top_spec.xml`.
- **Organized `verification/SB_TX/top_level/sbtx_top/` Structure:**
  - `components/agents/` — `ctrl_mod_agent/`, `sbrx_sbinit_agent/`, `sb_serial_agent/`.
  - `components/tests/` — `sbtx_top_base_test.svh`.
  - `components/sub_envs/` — Copied all non-test IP components from `verification/SB_TX/ip_level/` into `WR_Control_SBTX_env/`, `FIFO_SBTX_env/`, `Decoder_SBTX_env/`, `Priority_Encoder_SBTX_env/`, and `TX_FSM_SBTX_env/`.
  - `cfg_obj/` — All 7 top-level + 29 reused IP config objects (incl. `SBTX_fifo_status.svh`).
  - `interfaces/` — 3 new top interfaces (`sbtx_top_ctrl_mod_if.sv`, `sbtx_top_sbrx_if.sv`, `sbtx_top_sb_serial_if.sv`) + 12 reused IP interfaces.
  - `sequences/sequence_items/` — 3 new top items + 11 reused IP sequence items.
  - `sequences/` — Added base sequences for the 3 reused active/reactive agents: `wr_control_seqs/wr_control_sbtx_base_sequence.svh`, `uirb_seqs/Decoder_SBTX_uirb_base_seq.svh`, `phy_seqs/pe_sbtx_PHY_base_seq.svh`.
  - `packages/Universal_pkg.sv` — Copied from `rtl/pkg/Universal_pkg.sv` (foundation for splitting/reconciling new verification packages); `sim/compile.f` updated to compile `../packages/Universal_pkg.sv` and all 15 interfaces.
  - `packages/sbtx_top_pkg.sv` — Updated with full bottom-up include order (`cfg_obj` → `sequence_items` → `sequencers` → `drivers/monitors` → `agents` → `sequences` → `sub_env scb/cov/env` → `top scb/cov/env` → `tests/sbtx_top_base_test.svh`), `Universal_pkg` imports, `LTSM_state_e`, `FIFO_WIDTH`, `SBTX_fifo_status`, and `TX_FSM` constants.

### 9.2 Remaining Work (Ordered Resume Checklist)

1. **Packages & First Clean `vlog` Compile (Immediate Next Step):**
   - Derive/reconcile canonical packet/type package(s) from `packages/Universal_pkg.sv` and the 3 differing `packets_pkg.sv` copies (`wr_control_sbtx`, `fifo_sbtx`, `decoder_sbtx`), add to `sim/compile.f` before `sbtx_top_pkg.sv`, and uncomment `import packets_pkg::*;` in `packages/sbtx_top_pkg.sv`.
   - Fix relative RTL depth in `sim/compile.f`, `sim/run.do`, and `sbtx_top_spec.xml`: from `verification/SB_TX/top_level/sbtx_top/sim/` to repo root is **5 levels (`../../../../../rtl/`)**, not 4 (`../../../../rtl/`).
   - Verify clean QuestaSim `vlog -sv -f compile.f` with 0 errors.
2. **Top-Level Shell Integration (`M1` Completion, `enable_ip_envs = 0`):**
   - Update `tb/tb_top.sv`: instantiate reused IP interfaces (`wr_control_sbtx_if`, `Decoder_SBTX_uirb_if`, `pe_sbtx_in_if`, etc.), wire the remaining 12 DUT ports (`lp_cfg*`, `Encoder_*`/`PHY_Data_Marker`, `UIRB_*`), enforce **single-owner reset (`C1`)** by isolating reused IP driver reset outputs on dummy wires, and register all VIFs in `uvm_config_db`.
   - Update `cfg_obj/sbtx_top_env_cfg_obj.svh`: add `enable_ip_envs` (`C12`, default `0`) and reused IP VIF handles.
   - Update `components/sbtx_top_vseqr.svh`: add handles for `wr_ctrl_seqr`, `uirb_seqr`, and `phy_enc_seqr` (total 5 sub-sequencers).
   - Update `components/sbtx_top_environment.svh`: instantiate & connect the 5 sub-environments (active/reactive agents always on; passive white-box checkers gated by `enable_ip_envs`).
   - Run `sbtx_top_base_test` to confirm clean `RST_n`/`SB_RST_n` `0 → 1` bring-up with no `X`.
3. **Scoreboard, Adapters, SVAs & Smoke Bring-Up (`M2`: `CAT-01` `F01`–`F03`):**
   - Build `sbtx_d2d_pkt_to_beat_seq` + `sbtx_in_assembler` (`C2`) and reactive `Decoder_SBTX_uirb_reactive_seq` + `phy_drv` retry check (`C3`).
   - Replace lockstep `sbtx_top_scoreboard.svh` with dual-clock async architecture: 3 SB expected queues (`exp_phy_sb_q`, `exp_d2d_sb_q`, `exp_sbinit_q`) with multi-head OOO matching (`C5`), dual `exp_*_q`/`act_*_q` (`C6`), per-signal pulse/edge-filtered status queues + `ser_done` invariant (`C7`), `flush_on_reset()` (`C1`), and `wait_for_drain()` + `check_phase()` (`C10`).
   - Update `sbtx_top_sb_serial_monitor.svh` for LSB-first 64-bit deserialization + 64+32 UI check (`C9`).
   - Implement `sva/sbtx_top_sva.sv` & `sva/sbtx_internal_sva.sv` (incl. `C4` `Priority_Lock` assertion and `C8` `comp_msg` assertion).
4. **Coverage Collector & Feature Suites (`M3`–`M4`: `F04`–`F18`):**
   - Replace lockstep `sbtx_top_coverage.svh` with multi-stream event-driven covergroups mapped to `F01`–`F30` (`C11`).
   - Implement SBINIT (`F04`–`F09`), RDI Framing/Parity (`F10`–`F14`), Non-ACTIVE Protection (`F15`–`F16`), and Local UIRB RAR (`F17`–`F18`) sequences & tests.
5. **White-Box IP Envs, Arbitration/Credits/Drain, CDC Sweep & Closure (`M5`–`M7`: `F19`–`F30`):**
   - Build white-box TLM glue (`fifo_tlm_assembler`, `demux_tlm_adapter`, `fsm_tlm_assembler`) and 3 passive `SBCLK` agents (`CDC_Sync_agt`, `AsyncFIFO_agt`, `Timers_agt`) + passive bind IFs; enable `enable_ip_envs = 1`.
   - Implement `F19`–`F30` tests, CDC clock-ratio sweeps, regression runner integration (`regress_list.json`), and coverage closure.

