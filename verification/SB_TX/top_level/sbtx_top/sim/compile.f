# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../../../../../rtl/sb/tx
+incdir+../../../../../rtl/pkg

# 1. RTL Files
../packages/Universal_pkg.sv
../../../../../rtl/sb/tx/BIT_SYNC_SBTX.sv
../../../../../rtl/sb/tx/fifo_mem_SBTX.sv
../../../../../rtl/sb/tx/fifo_WR_SBTX.sv
../../../../../rtl/sb/tx/fifo_RD_SBTX.sv
../../../../../rtl/sb/tx/Async_FIFO_SBTX.sv
../../../../../rtl/sb/tx/FIFO_SBTX_Memory.sv
../../../../../rtl/sb/tx/FIFO_SBTX.sv
../../../../../rtl/sb/tx/WR_Control_SBTX.sv
../../../../../rtl/sb/tx/Decoder_SBTX.sv
../../../../../rtl/sb/tx/Demux_SBTX.sv
../../../../../rtl/sb/tx/Priority_Encoder_SBTX.sv
../../../../../rtl/sb/tx/Credits_Handler_SBTX.sv
../../../../../rtl/sb/tx/Level_Sync_SBTX.sv
../../../../../rtl/sb/tx/Gray_Synchronizer_SBTX.sv
../../../../../rtl/sb/tx/Pulse_Syncsf_SBTX.sv
../../../../../rtl/sb/tx/Pulse_Synchfs_SBTX.sv
../../../../../rtl/sb/tx/Timer_ms_SBTX.sv
../../../../../rtl/sb/tx/Timer_SBTX.sv
../../../../../rtl/sb/tx/FSM_SBTX.sv
../../../../../rtl/sb/tx/Clk_Gate_SBTX.sv
../../../../../rtl/sb/tx/Pattern_Generator_SBTX.sv
../../../../../rtl/sb/tx/MUX_SBTX.sv
../../../../../rtl/sb/tx/Serializer_SBTX.sv
../../../../../rtl/sb/tx/SB_TX_TOP.sv

# 2. Interfaces
../interfaces/sbtx_top_ctrl_if.sv
../interfaces/sbtx_top_sbrx_if.sv
../interfaces/sbtx_top_sbrx_comp_if.sv
../interfaces/sbtx_top_sb_serial_if.sv
../interfaces/wr_control_sbtx_if.sv
../interfaces/fifo_sbtx_if.sv
../interfaces/Decoder_SBTX_control_if.sv
../interfaces/Decoder_SBTX_demux_if.sv
../interfaces/Decoder_SBTX_fifo_if.sv
../interfaces/Decoder_SBTX_pe_if.sv
../interfaces/Decoder_SBTX_uirb_if.sv
../interfaces/pe_sbtx_in_if.sv
../interfaces/pe_sbtx_out_if.sv
../interfaces/fsm_sbtx_if.sv
../interfaces/fifo_bfm_if.sv

# 3. Verification Packages
../packages/packets_pkg.sv
../packages/sbtx_top_pkg.sv

# 4. SystemVerilog Assertions (SVA Bind Module)
../sva/sbtx_top_sva.sv

# 5. Top-Level Testbench
../tb/tb_top.sv
