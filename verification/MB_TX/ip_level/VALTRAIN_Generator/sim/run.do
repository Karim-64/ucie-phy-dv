vlib work


vlog ../RTL/*.sv +cover

# Compile UVM package, interface, and testbench
vlog +incdir+.. ../packages/VALTRAIN_Generator_pkg.sv ../interfaces/VALTRAIN_Generator_if.sv ../tb/tb_top.sv +cover -covercells

# Elaborate and run
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=VALTRAIN_Generator_base_test

coverage save VALTRAIN_Generator_coverage.ucdb -onexit -du work.VALTRAIN_Generator
# >>> Detailed coverage written to coverage_detailed_report.txt
coverage exclude -du VALTRAIN_Generator -togglenode iteration_count
coverage exclude -du VALTRAIN_Generator -togglenode Valid

run 0

do wave.do

run -all

coverage save VALTRAIN_Generator_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.VALTRAIN_Generator -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary


# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.VALTRAIN_Generator -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"
