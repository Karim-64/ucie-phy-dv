# ==============================================================================
# TEST SELECTION VIA PARAMETER:
#   do run.do   -> Pattern_detector_SBRX_base_test            (All Categories)
#   do run.do 0 -> Pattern_detector_SBRX_base_test            (All Categories)
#   do run.do 1 -> Pattern_detector_SBRX_cat1_reset_test      (CAT-01: Reset & Initialization)
#   do run.do 2 -> Pattern_detector_SBRX_cat2_pattern_test    (CAT-02: Clock Pattern Detection)
#   do run.do 3 -> Pattern_detector_SBRX_cat3_sbinit_test     (CAT-03: SBINIT Out of Reset)
#   do run.do 4 -> Pattern_detector_SBRX_cat4_valid_test      (CAT-04: data_valid Gating)
#   do run.do 5 -> Pattern_detector_SBRX_cat5_sequencing_test (CAT-05: Sequencing & Exclusivity)
#   do run.do 6 -> Pattern_detector_SBRX_cat6_corner_test     (CAT-06: Corner Cases & Stress)
# ==============================================================================
if {[info exists argc] && $argc >= 1} {
    set test_id $1
} else {
    set test_id 0
}

switch -- $test_id {
    0 { set TEST_NAME "Pattern_detector_SBRX_base_test" }
    1 { set TEST_NAME "Pattern_detector_SBRX_cat1_reset_test" }
    2 { set TEST_NAME "Pattern_detector_SBRX_cat2_pattern_test" }
    3 { set TEST_NAME "Pattern_detector_SBRX_cat3_sbinit_test" }
    4 { set TEST_NAME "Pattern_detector_SBRX_cat4_valid_test" }
    5 { set TEST_NAME "Pattern_detector_SBRX_cat5_sequencing_test" }
    6 { set TEST_NAME "Pattern_detector_SBRX_cat6_corner_test" }
    default {
        echo "=================================================="
        echo "ERROR: Invalid test selector '$test_id'"
        echo "Usage: do run.do <0..6>"
        echo "  0 -> Pattern_detector_SBRX_base_test (All Categories)"
        echo "  1 -> Pattern_detector_SBRX_cat1_reset_test (CAT-01)"
        echo "  2 -> Pattern_detector_SBRX_cat2_pattern_test (CAT-02)"
        echo "  3 -> Pattern_detector_SBRX_cat3_sbinit_test (CAT-03)"
        echo "  4 -> Pattern_detector_SBRX_cat4_valid_test (CAT-04)"
        echo "  5 -> Pattern_detector_SBRX_cat5_sequencing_test (CAT-05)"
        echo "  6 -> Pattern_detector_SBRX_cat6_corner_test (CAT-06)"
        echo "=================================================="
        return
    }
}

echo "=================================================="
echo ">>> SELECTED TEST ($test_id): $TEST_NAME"
echo "=================================================="

vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/*.sv +cover

# 2. Compile UVM package, interface, SVA module, and testbench
vlog +incdir+../ ../packages/Pattern_detector_SBRX_pkg.sv ../interfaces/Pattern_detector_SBRX_if.sv ../interfaces/Pattern_detector_SBRX_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate selected test
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=$TEST_NAME

run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save Pattern_detector_SBRX_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY ($TEST_NAME)"
echo "=================================================="
coverage report -du=work.Pattern_detector_SBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA DIRECTIVES SUMMARY"
echo "=================================================="
coverage report -directive -summary

# Detailed breakdown to file: DUT code coverage, covergroups, and SVA directives
coverage report -output coverage_detailed_report.txt -details -du=work.Pattern_detector_SBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -directive

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# quit -f
