vlib work

vlog ../RTL/*.sv +cover

# Compile UVM package, interface, and testbench
vlog +incdir+.. ../packages/PerLaneID_Generator_pkg.sv ../interfaces/PerLaneID_Generator_if.sv ../tb/tb_top.sv +cover -covercells

# Elaborate and run
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=PerLaneID_Generator_base_test


coverage exclude -du PerLaneID_Generator -togglenode iteration_count
coverage exclude -du PerLaneID_Generator -togglenode Valid
coverage exclude -src ../RTL/PerLaneID_Generator.sv -line 50 -code b
coverage exclude -clear -src ../RTL/PerLaneID_Generator.sv -code b -line 50
coverage exclude -src ../RTL/PerLaneID_Generator.sv -line 50 -code b
coverage exclude -src ../RTL/PerLaneID_Generator.sv -line 102 -code b

run 0

do wave.do

onfinish stop
run -all

coverage save PerLaneID_Generator_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage exclude -src ../RTL/PerLaneID_Generator.sv -line 30 -code c
coverage report -du=work.PerLaneID_Generator -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.PerLaneID_Generator -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert
coverage report -output assertions_report.txt -details -assert

echo ">>> Detailed coverage written to coverage_detailed_report.txt"
