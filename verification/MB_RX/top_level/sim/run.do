# ==============================================================================
# QuestaSim Run Script for MB_RX Top-Level UVM Environment
# Usage (from verification/MB_RX/top_level/sim/):
#   do run.do
# ==============================================================================

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# 1. Compile RTL, leaf UVM packages/interfaces, and MB_RX top-level UVM TB
vlog -sv -f compile.f +cover -covercells

# 2. Elaborate and simulate
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=mbrx_top_base_test

run 0
# do dump.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save mbrx_top_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY (MB_RX_ports)"
echo "=================================================="
coverage report -du=work.MB_RX_ports -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA ASSERTION COVERAGE SUMMARY"
echo "=================================================="
coverage report -assert -summary

coverage report -output coverage_detailed_report.txt -details -du=work.MB_RX_ports -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
