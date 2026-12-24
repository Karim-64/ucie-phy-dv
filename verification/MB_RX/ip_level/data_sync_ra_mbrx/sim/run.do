vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/*.sv +cover

# 2. Compile UVM package, interface, and testbench 
vlog +incdir+../ ../packages/data_sync_ra_mbrx_pkg.sv ../interfaces/data_sync_ra_mbrx_if.sv ../tb/data_sync_ra_mbrx_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
vsim -voptargs=+acc -classdebug -assertdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=data_sync_ra_mbrx_base_test

run 0
# do wave.do
onfinish stop
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save data_sync_ra_mbrx_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Data_Sync_RA_MBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA (ASSERTIONS & COVER DIRECTIVES) SUMMARY"
echo "=================================================="
coverage report -assert -directive -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups and SVA appended
coverage report -output coverage_detailed_report.txt -details -du=work.Data_Sync_RA_MBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert -directive

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# quit -f