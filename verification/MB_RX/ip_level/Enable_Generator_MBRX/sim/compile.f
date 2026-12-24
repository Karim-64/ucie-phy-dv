# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../RTL

# 1. RTL Files (replace wildcard with ordered files if RTL packages exist)
../RTL/Universal_pkg.sv
../RTL/Enable_Generator_MBRX_fixed.sv

# 2. Interfaces
../interfaces/Enable_Generator_MBRX_if.sv

# 3. Verification Packages
../packages/Enable_Generator_MBRX_pkg.sv

# 4. SystemVerilog Assertions (SVA Bind Module)
../sva/Enable_Generator_MBRX_sva.sv

# 5. Top-Level Testbench
../tb/tb_top.sv
