vlib work

# 1. Compile RTL (Universal_pkg first) with code coverage enabled
vlog ../RTL/Universal_pkg.sv ../RTL/FSM_SBTX.sv +cover

# 2. Compile interfaces, UVM package, BFMs, and testbench
vlog +incdir+../ ../interfaces/fsm_sbtx_if.sv ../interfaces/fifo_bfm_if.sv ../packages/fsm_sbtx_pkg.sv ../tb/BFMs/Timer_SBTX.sv ../tb/BFMs/Timer_ms_SBTX.sv ../tb/BFMs/fifo_bfm.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -onfinish stop: UVM ends the test with $finish. By default vsim then exits (batch mode)
#    or asks for confirmation (GUI), so everything after "run -all" never executes and no
#    coverage report is produced. With "stop" the simulator stays loaded after $finish and
#    this script continues on to the coverage commands below.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=fsm_sbtx_base_test

run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save fsm_sbtx_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.TX_FSM_SBTX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.TX_FSM_SBTX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
