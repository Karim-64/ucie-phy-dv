# ==============================================================================
# All_Lanes_LFSR_MBRX Regression & Coverage Run Script
# Usage (from sim/):
#   do run.do                         -> runs all 6 tests (TC-01..TC-26) + merges coverage
#   do run.do lfsr_mbtrain_4k_test    -> runs a single specified test case
# ==============================================================================

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

file mkdir logs
file mkdir ucdb

# 1. Compile RTL in dependency order with code coverage enabled
vlog ../RTL/Universal_pkg.sv ../RTL/All_Lanes_LFSR_MBRX.sv +cover

# 2. Compile interface, UVM package, and testbench (interface before package)
vlog +incdir+../ ../interfaces/All_Lanes_LFSR_MBRX_if.sv ../packages/All_Lanes_LFSR_MBRX_pkg.sv ../tb/tb_top.sv +cover -covercells

# 3. Test list (default: all 6 consolidated tests; override with 1st argument if provided)
if {[info exists 1] && $1 ne ""} {
    set test_list [list $1]
} else {
    set test_list [list \
        lfsr_reset_ctrl_test \
        lfsr_bypass_test \
        lfsr_mbtrain_4k_test \
        lfsr_active_test \
        lfsr_opcode_corner_test \
        lfsr_random_soak_test \
    ]
}

# 4. Run each test case and save per-test log & UCDB coverage
set ucdb_list [list]
foreach t $test_list {
    echo "=================================================="
    echo ">>> RUNNING TEST: $t"
    echo "=================================================="

    vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -l logs/${t}.log +UVM_TESTNAME=${t}
    onfinish stop
    run -all
    coverage save ucdb/${t}.ucdb
    lappend ucdb_list ucdb/${t}.ucdb
    quit -sim
}

# ==============================================================================
# 5. MERGED COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
set merged_ucdb All_Lanes_LFSR_MBRX_merged.ucdb
if {[llength $ucdb_list] == 1} {
    file copy -force [lindex $ucdb_list 0] $merged_ucdb
} else {
    eval vcover merge $merged_ucdb $ucdb_list
}

echo "=================================================="
echo ">>> MERGED DUT CODE COVERAGE SUMMARY"
echo "=================================================="
vcover report -du=work.All_Lanes_LFSR_MBRX -code bcesft -summary $merged_ucdb

echo "=================================================="
echo ">>> MERGED FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
vcover report -cvg -summary $merged_ucdb

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
vcover report -output coverage_detailed_report.txt -details -du=work.All_Lanes_LFSR_MBRX -code bcesft $merged_ucdb
vcover report -output coverage_detailed_report.txt -append -details -cvg $merged_ucdb

echo ">>> Per-test logs written to logs/<test>.log"
echo ">>> Merged coverage saved to $merged_ucdb"
echo ">>> Detailed coverage written to coverage_detailed_report.txt"
