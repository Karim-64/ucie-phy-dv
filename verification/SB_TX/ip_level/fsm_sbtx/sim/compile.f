# QuestaSim Compilation File List (compile.f)
# Paths are relative to sim/ (cwd of vlog in regress.py)

+incdir+..
+incdir+../RTL

# 1. RTL Packages & Modules (packages must compile before modules that import them)
../RTL/Universal_pkg.sv
../RTL/FSM_SBTX.sv

# 2. Interfaces (must compile before fsm_sbtx_pkg which uses virtual interface handles)
../interfaces/fsm_sbtx_if.sv
../interfaces/fifo_bfm_if.sv

# 3. Verification Package (config objects, seq_item, sequencer, T01..T17 seqs, components, T01..T17 tests)
../packages/fsm_sbtx_pkg.sv

# 4. Reactive BFMs
../tb/BFMs/Timer_SBTX.sv
../tb/BFMs/Timer_ms_SBTX.sv
../tb/BFMs/fifo_bfm.sv

# 5. Top-Level Testbench
../tb/tb_top.sv
