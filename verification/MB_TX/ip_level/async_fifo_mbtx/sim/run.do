# Run from the sim directory: vsim -c -do run.do

vlib work

# 1. Compile RTL (MB-TX asynchronous FIFO)
vlog -sv ../RTL/async_fifo_mbtx.sv +cover

# 2. Compile interface BEFORE package (config objects contain virtual interface)
vlog -sv ../interfaces/async_fifo_mbtx_if.sv +cover

# 3. Compile assertions (bound in tb_top)
vlog -sv ../RTL/async_fifo_mbtx_assertions.sv +cover

# 4. Compile UVM package and testbench top
vlog -sv +incdir+../ ../packages/async_fifo_mbtx_pkg.sv ../tb/tb_top.sv +cover -covercells

# 5. Simulate. Change plusargs to exercise different clock ratios/phase.
#    Default write clock half-period = 5 ns, read clock half-period = 7 ns,
#    read clock phase = 0.25 ns.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop \
     +UVM_TESTNAME=async_fifo_mbtx_base_test \
     +LCLK_HALF_NS=20 +MB_HALF_NS=5 +MB_PHASE_NS=0.25

run 0
# add wave -r sim:/tb_top/*

coverage exclude -du Async_FIFO -togglenode i

run -all

# 6. Coverage
coverage save async_fifo_mbtx_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Async_FIFO -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

coverage report -output coverage_detailed_report.txt -details -du=work.Async_FIFO -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"
# quit -f
