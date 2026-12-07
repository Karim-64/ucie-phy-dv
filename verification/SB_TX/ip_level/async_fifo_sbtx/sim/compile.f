# QuestaSim Compilation File List (compile.f)
# Rule: Include directories first, then interfaces, packages, RTL, assertions, and top TB.

+incdir+../

# 1. Interfaces (compiled before package; config objects reference virtual interface)
../interfaces/async_fifo_sbrx_if.sv

# 2. Packages (must compile before modules that import them)
../packages/async_fifo_sbrx_pkg.sv

# 3. RTL (Async_fifo_SBTX) & Black-Box Assertions
../RTL/sbtx_async_fifo/BIT_SYNC_SBTX.sv
../RTL/sbtx_async_fifo/fifo_mem_SBTX.sv
../RTL/sbtx_async_fifo/fifo_WR_SBTX.sv
../RTL/sbtx_async_fifo/fifo_RD_SBTX.sv
../RTL/sbtx_async_fifo/Async_FIFO_SBTX.sv
../RTL/async_fifo_sbtx_assertions.sv

# 4. Top-Level Testbench
../tb/tb_top.sv
