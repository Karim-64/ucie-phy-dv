vlib work

# 1. Compile RTL with code coverage enabled
vlog +incdir+../../../../rtl/pkg ../../../../rtl/pkg/Universal_pkg.sv ../../../../rtl/sb/tx/BIT_SYNC_SBTX.sv ../../../../rtl/sb/tx/fifo_mem_SBTX.sv ../../../../rtl/sb/tx/fifo_WR_SBTX.sv ../../../../rtl/sb/tx/fifo_RD_SBTX.sv ../../../../rtl/sb/tx/Async_FIFO_SBTX.sv ../../../../rtl/sb/tx/FIFO_SBTX_Memory.sv ../../../../rtl/sb/tx/FIFO_SBTX.sv ../../../../rtl/sb/tx/WR_Control_SBTX.sv ../../../../rtl/sb/tx/Decoder_SBTX.sv ../../../../rtl/sb/tx/Demux_SBTX.sv ../../../../rtl/sb/tx/Priority_Encoder_SBTX.sv ../../../../rtl/sb/tx/Credits_Handler_SBTX.sv ../../../../rtl/sb/tx/Level_Sync_SBTX.sv ../../../../rtl/sb/tx/Gray_Synchronizer_SBTX.sv ../../../../rtl/sb/tx/Pulse_Syncsf_SBTX.sv ../../../../rtl/sb/tx/Pulse_Synchfs_SBTX.sv ../../../../rtl/sb/tx/Timer_ms_SBTX.sv ../../../../rtl/sb/tx/Timer_SBTX.sv ../../../../rtl/sb/tx/FSM_SBTX.sv ../../../../rtl/sb/tx/Clk_Gate_SBTX.sv ../../../../rtl/sb/tx/Pattern_Generator_SBTX.sv ../../../../rtl/sb/tx/MUX_SBTX.sv ../../../../rtl/sb/tx/Serializer_SBTX.sv ../../../../rtl/sb/tx/SB_TX_TOP.sv +cover

# 2. Compile UVM package, interfaces, SVA, and testbench
vlog +incdir+../ ../interfaces/sbtx_top_ctrl_mod_if.sv ../interfaces/sbtx_top_sbrx_if.sv ../interfaces/sbtx_top_sb_serial_if.sv ../packages/sbtx_top_pkg.sv ../sva/sbtx_top_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -onfinish stop: UVM ends the test with $finish. By default vsim then exits (batch mode)
#    or asks for confirmation (GUI), so everything after "run -all" never executes and no
#    coverage report is produced. With "stop" the simulator stays loaded after $finish and
#    this script continues on to the coverage commands below.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=sbtx_top_base_test

run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save sbtx_top_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.SB_TX_Top -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA ASSERTION COVERAGE SUMMARY"
echo "=================================================="
coverage report -assert -summary

# Detailed breakdown to file: DUT code coverage, covergroups, and SVA assertions
coverage report -output coverage_detailed_report.txt -details -du=work.SB_TX_Top -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
