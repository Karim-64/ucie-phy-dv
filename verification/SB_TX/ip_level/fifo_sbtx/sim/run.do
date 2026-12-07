# ==============================================================================
# Batch Execution Script with Coverage Collection (Console Only)
# ==============================================================================
quit -sim

set TEST_NAME FIFO_SBTX_data_marker_test

set SEED 201
set VERBOSITY UVM_HIGH

# 1. Create work library
if {[file exists work]} { vdel -all }
vlib work

# 2. Compile packages/interface/TB without code coverage, and design modules with code coverage enabled
vlog +incdir+../ ../RTL/Universal_pkg.sv ../packages/packets_pkg.sv ../packages/FIFO_SBTX_pkg.sv ../interfaces/FIFO_SBTX_if.sv
vlog ../RTL/FIFO_SBTX_Memory.sv ../RTL/FIFO_SBTX.sv +cover=bcesft
vlog +incdir+../ ../tb/SVA.sv ../tb/tb_top.sv

# 3. Elaborate and simulate
#    "-onfinish stop" keeps simulator loaded after $finish so coverage commands execute
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=$TEST_NAME +UVM_VERBOSITY=$VERBOSITY -sv_seed $SEED

# 4. Log signals to WLF file without opening GUI windows
log -r /*
add wave /tb_top/FIFO_SBTX_if_inst/*

run 0
# Add scoreboard pass/fail step counters
add wave -group "Scoreboard Stats" -radix unsigned /uvm_root/uvm_test_top/env/sb/fail_count
add wave -group "Scoreboard Stats" -radix unsigned /uvm_root/uvm_test_top/env/sb/pass_count
add wave -group "Scoreboard Stats"  /uvm_root/uvm_test_top/env/sb/data_ref

# 5. Run test to completion
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
do cov_exclude.do
coverage save FIFO_SBTX_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.FIFO_SBTX -code bcesft 

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.FIFO_SBTX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
quit -f