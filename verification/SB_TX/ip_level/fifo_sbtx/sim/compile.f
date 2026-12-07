# +incdir+ points one level up so package inclusions find cfg_obj/, components/, sequences/
+incdir+../

# 1. Packages (compiled before modules that import them)
../RTL/Universal_pkg.sv
../packages/packets_pkg.sv
../packages/FIFO_SBTX_pkg.sv

# 2. Interfaces
../interfaces/FIFO_SBTX_if.sv

# 3. RTL Modules
../RTL/FIFO_SBTX_Memory.sv
../RTL/FIFO_SBTX.sv

# 4. Top-Level Testbench & Assertions
../tb/SVA.sv
../tb/tb_top.sv