vlib work

# 1. Compile RTL + SVA bind with code coverage enabled
vlog ../RTL/Pulse_Synch_MBRX.sv +cover

# 2. Compile UVM package, interfaces, and testbench
vlog +incdir+../ ../interfaces/toggle_synchronizer_fast_if.sv ../interfaces/toggle_synchronizer_slow_if.sv ../packages/toggle_synchronizer_pkg.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -onfinish stop: UVM ends the test with $finish. By default vsim then exits (batch mode)
#    or asks for confirmation (GUI), so everything after "run -all" never executes and no
#    coverage report is produced. With "stop" the simulator stays loaded after $finish and
#    this script continues on to the coverage commands below.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=toggle_synchronizer_base_test

run 0
# do wave.do
add wave -position insertpoint sim:/tb_top/toggle_synchronizer_slow_if_inst/*
add wave -position insertpoint sim:/tb_top/toggle_synchronizer_fast_if_inst/*
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save toggle_synchronizer_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.toggle_synchronizer_MBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.toggle_synchronizer_MBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
