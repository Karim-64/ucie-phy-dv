# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../RTL

# 1. RTL Files
../RTL/Universal_pkg.sv
../RTL/Priority_Encoder_SBTX.sv

# 2. Interfaces
../interfaces/pe_sbtx_in_if.sv
../interfaces/pe_sbtx_out_if.sv

# 3. Verification Packages
../packages/pe_sbtx_pkg.sv

# 4. Top-Level Testbench
../tb/tb_top.sv
