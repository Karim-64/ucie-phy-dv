# ==============================================================================
# TEST SELECTION
#   Choose which test to run in EITHER of two ways:
#   1) Pass an argument in Questa Transcript:
#        do run.do                  -> runs DEFAULT_TEST below
#        do run.do all              -> PriorityRegisterBlock_SBRX_base_test (all 10 categories)
#        do run.do 1  | reset          -> PriorityRegisterBlock_SBRX_reset_test          (PR-01)
#        do run.do 2  | src_avail      -> PriorityRegisterBlock_SBRX_src_avail_test      (PR-02)
#        do run.do 3  | arbitration    -> PriorityRegisterBlock_SBRX_arbitration_test    (PR-03)
#        do run.do 4  | credit         -> PriorityRegisterBlock_SBRX_credit_test         (PR-04)
#        do run.do 5  | clk_hs         -> PriorityRegisterBlock_SBRX_clk_hs_test         (PR-05)
#        do run.do 6  | data_integrity -> PriorityRegisterBlock_SBRX_data_integrity_test (PR-06)
#        do run.do 7  | protocol       -> PriorityRegisterBlock_SBRX_protocol_test       (PR-07)
#        do run.do 8  | ordering       -> PriorityRegisterBlock_SBRX_ordering_test       (PR-08)
#        do run.do 9  | stress         -> PriorityRegisterBlock_SBRX_stress_test         (PR-09)
#        do run.do 10 | error_inj      -> PriorityRegisterBlock_SBRX_error_inj_test      (PR-10)
#   2) Or change DEFAULT_TEST below and run `do run.do`:
# ==============================================================================
set DEFAULT_TEST "all"

if {$argc >= 1} {
    set sel $1
} else {
    set sel $DEFAULT_TEST
}

switch -exact -- $sel {
    "0"  - "all" - "base"           { set TEST_NAME "PriorityRegisterBlock_SBRX_base_test" }
    "1"  - "pr01" - "reset"          { set TEST_NAME "PriorityRegisterBlock_SBRX_reset_test" }
    "2"  - "pr02" - "src_avail"      { set TEST_NAME "PriorityRegisterBlock_SBRX_src_avail_test" }
    "3"  - "pr03" - "arbitration"    { set TEST_NAME "PriorityRegisterBlock_SBRX_arbitration_test" }
    "4"  - "pr04" - "credit"         { set TEST_NAME "PriorityRegisterBlock_SBRX_credit_test" }
    "5"  - "pr05" - "clk_hs"         { set TEST_NAME "PriorityRegisterBlock_SBRX_clk_hs_test" }
    "6"  - "pr06" - "data_integrity" { set TEST_NAME "PriorityRegisterBlock_SBRX_data_integrity_test" }
    "7"  - "pr07" - "protocol"       { set TEST_NAME "PriorityRegisterBlock_SBRX_protocol_test" }
    "8"  - "pr08" - "ordering"       { set TEST_NAME "PriorityRegisterBlock_SBRX_ordering_test" }
    "9"  - "pr09" - "stress"         { set TEST_NAME "PriorityRegisterBlock_SBRX_stress_test" }
    "10" - "pr10" - "error_inj"      { set TEST_NAME "PriorityRegisterBlock_SBRX_error_inj_test" }
    default                          { set TEST_NAME $sel }
}

echo "=================================================="
echo ">>> SELECTED UVM TEST: $TEST_NAME"
echo "=================================================="

vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/*.sv +cover

# 2. Compile UVM package, interface, black-box assertions, and testbench
vlog +incdir+../ +incdir+../sequences +incdir+../sequences/test_sequences +incdir+../components +incdir+../components/tests ../packages/PriorityRegisterBlock_SBRX_pkg.sv ../interfaces/PriorityRegisterBlock_SBRX_if.sv ../assertions/PriorityRegisterBlock_SBRX_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -assertdebug: tracks SVA assertion pass/attempt counts and enables Assertions pane in GUI.
#    -onfinish stop: keeps simulator loaded after UVM $finish so coverage reports execute below.
vsim -voptargs=+acc -classdebug -assertdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=$TEST_NAME

run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE EXCLUSIONS & REPORTING (CODE, COVERGROUPS & SVA ASSERTIONS)
# ==============================================================================
# Exclude structurally unreachable implicit "All False" branch at line 171:
# Reaching line 171 requires select_half=1 && clk_hs_start=0, which is only entered
# one cycle after arbitration sets select_half<=1 alongside one of {sync,comp,req}_rd_en<=1.
coverage exclude -du PriorityRegisterBlock_SBRX -linerange 171 -code b -allfalse -comment "Unreachable implicit else: select_half=1 && clk_hs_start=0 guarantees one *_rd_en is 1"

coverage save PriorityRegisterBlock_SBRX_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY ($TEST_NAME)"
echo "=================================================="
coverage report -du=work.PriorityRegisterBlock_SBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY ($TEST_NAME)"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA ASSERTIONS & COVER DIRECTIVES SUMMARY ($TEST_NAME)"
echo "=================================================="
coverage report -assert -summary
coverage report -directive -summary

# Detailed breakdown to file: DUT code coverage, covergroups, SVA assertions, and cover directives
coverage report -output coverage_detailed_report.txt -details -du=work.PriorityRegisterBlock_SBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert
coverage report -output coverage_detailed_report.txt -append -details -directive

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
