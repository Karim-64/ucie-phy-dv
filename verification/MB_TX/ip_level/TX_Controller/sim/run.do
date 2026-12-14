vlib work

vlog ../RTL/*.sv +cover

# Compile UVM package, interface, and testbench
vlog +incdir+.. ../interfaces/TX_Controller_if.sv ../interfaces/VALTRAIN_Generator_bfm_if.sv ../interfaces/Byte_Mapper_bfm_if.sv ../interfaces/PerLaneID_Generator_bfm_if.sv ../packages/TX_Controller_pkg.sv ../tb/VALTRAIN_Generator_bfm.sv ../tb/Byte_Mapper_bfm.sv ../tb/PerLaneID_Generator_bfm.sv ../tb/tb_top.sv +cover -covercells

# Elaborate and run
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all +UVM_TESTNAME=TX_Controller_base_test

do wave.do
run -all

# Report the measured RTL without a line-number exclusion.
coverage save TX_Controller_coverage.ucdb

coverage report -output code_coverage_report.txt -details -du=work.TX_Controller -code bcesft
coverage report -output functional_coverage_report.txt -details -cvg
coverage report -assert -details -output assertion_coverage_report.txt
coverage report -directive -details -append -output assertion_coverage_report.txt

echo "Code coverage report written to code_coverage_report.txt"
echo "Functional coverage report written to functional_coverage_report.txt"
echo "Assertion coverage report written to assertion_coverage_report.txt"


