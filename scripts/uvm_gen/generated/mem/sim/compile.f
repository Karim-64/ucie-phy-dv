# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../RTL

# 1. RTL Files (replace wildcard with ordered files if RTL packages exist)
../RTL/*.sv

# 2. Interfaces
../interfaces/mem_if.sv

# 3. Verification Packages
../packages/mem_pkg.sv

# 4. Top-Level Testbench
../tb/tb_top.sv
