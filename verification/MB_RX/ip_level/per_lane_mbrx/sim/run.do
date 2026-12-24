vlib work

# 1. Compile RTL with code coverage enabled (compile package before DUT)
vlog ../RTL/Universal_pkg.sv ../RTL/Per_Lane_MBRX.sv +cover

# 2. Compile UVM package, interface, SVA, and testbench 
vlog +incdir+../ ../packages/per_lane_mbrx_pkg.sv ../interfaces/per_lane_mbrx_if.sv ../tb/per_lane_mbrx_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=per_lane_mbrx_base_test

run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save per_lane_mbrx_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Per_Lane_MBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.Per_Lane_MBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# quit -f