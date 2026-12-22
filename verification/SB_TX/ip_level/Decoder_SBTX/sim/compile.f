# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../RTL

# 1. RTL Files
../RTL/Universal_pkg.sv
../RTL/Decoder_SBTX.sv

# 2. Interfaces
../interfaces/Decoder_SBTX_control_if.sv
../interfaces/Decoder_SBTX_demux_if.sv
../interfaces/Decoder_SBTX_fifo_if.sv
../interfaces/Decoder_SBTX_pe_if.sv
../interfaces/Decoder_SBTX_uirb_if.sv

# 3. Verification Packages
../packages/packets_pkg.sv
../packages/Decoder_SBTX_pkg.sv

# 4. SystemVerilog Assertions (SVA Bind Module)
../sva/Decoder_SBTX_sva.sv

# 5. Top-Level Testbench
../tb/tb_top.sv