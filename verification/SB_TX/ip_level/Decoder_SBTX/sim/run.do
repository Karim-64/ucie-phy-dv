set TEST_NAME Decoder_SBTX_back_to_back_streaming_test
set SEED random

catch {quit -sim}

vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/Universal_pkg.sv ../RTL/Decoder_SBTX.sv +cover

# 2. Compile UVM package, interfaces, SVA, and testbench
vlog +incdir+../ ../packages/packets_pkg.sv ../interfaces/Decoder_SBTX_control_if.sv ../interfaces/Decoder_SBTX_demux_if.sv ../interfaces/Decoder_SBTX_fifo_if.sv ../interfaces/Decoder_SBTX_pe_if.sv ../interfaces/Decoder_SBTX_uirb_if.sv ../packages/Decoder_SBTX_pkg.sv ../sva/Decoder_SBTX_sva.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -onfinish stop: UVM ends the test with $finish. By default vsim then exits (batch mode)
#    or asks for confirmation (GUI), so everything after "run -all" never executes and no
#    coverage report is produced. With "stop" the simulator stays loaded after $finish and
#    this script continues on to the coverage commands below.
vsim -voptargs=+acc -classdebug -sv_seed $SEED work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=$TEST_NAME

# ==============================================================================
# WAVEFORM SETUP — INTERFACE GROUPS & DUT (STATIC HIERARCHY BEFORE run 0)
# ==============================================================================
add wave -noupdate -group "Control IF" /tb_top/control_if/*
add wave -noupdate -group "FIFO IF"    /tb_top/fifo_if/*
add wave -noupdate -group "PE IF"      /tb_top/pe_if/*
add wave -noupdate -group "Demux IF"   /tb_top/demux_if/*
add wave -noupdate -group "UIRB IF"    /tb_top/uirb_if/*
add wave -noupdate -group "DUT"        /tb_top/dut/*

# Advance to 0 ns so UVM build_phase instantiates uvm_test_top.env and the scoreboard
run 0

# ==============================================================================
# WAVEFORM SETUP — SCOREBOARD REFERENCES & STATISTIC COUNTERS (DYNAMIC CLASSES)
# ==============================================================================
add wave -noupdate -group "SB References" \
  /uvm_test_top/env/sb/fifo_exp_out \
  /uvm_test_top/env/sb/pe_exp_out \
  /uvm_test_top/env/sb/demux_exp_out \
  /uvm_test_top/env/sb/uirb_exp_out

add wave -noupdate -group "SB Counters" -radix unsigned \
  /uvm_test_top/env/sb/pass_count \
  /uvm_test_top/env/sb/error_count 
run 0
# do wave.do
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
do cov_exclude.do
coverage save Decoder_SBTX_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Decoder_SBTX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

echo "=================================================="
echo ">>> SVA ASSERTION COVERAGE SUMMARY"
echo "=================================================="
coverage report -assert -summary

# Detailed breakdown to file: DUT code coverage, covergroups, and SVA assertions
coverage report -output coverage_detailed_report.txt -details -du=work.Decoder_SBTX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg
coverage report -output coverage_detailed_report.txt -append -details -assert

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f