vlib work

# 1. Compile RTL with code coverage enabled
vlog ../RTL/Universal_pkg.sv ../RTL/Pulse_Synch_MBRX.sv ../RTL/Timer_MBRX.sv ../RTL/WR_Control_MBRX.sv ../RTL/BIT_SYNC_MBRX.sv ../RTL/fifo_mem_MBRX.sv ../RTL/fifo_RD_MBRX.sv ../RTL/fifo_WR_MBRX.sv ../RTL/Async_FIFO_MBRX.sv ../RTL/Demapper_MBRX.sv +cover

# 2. Compile UVM package, interfaces, and testbench
vlog +incdir+../ ../interfaces/Demapper_MBRX_mb_in_if.sv ../interfaces/Demapper_MBRX_lclk_out_if.sv ../interfaces/async_fifo_interfaces/async_fifo_mbrx_if.sv ../interfaces/timer_interfaces/Timer_MBRX_if.sv ../interfaces/wr_control_interfaces/wr_control_if.sv ../interfaces/toggle_sync_interfaces/toggle_synchronizer_fast_if.sv ../interfaces/toggle_sync_interfaces/toggle_synchronizer_slow_if.sv ../packages/Demapper_MBRX_pkg.sv ../tb/tb_top.sv +cover -covercells

# 3. Elaborate and simulate
#    -onfinish stop: UVM ends the test with $finish. By default vsim then exits (batch mode)
#    or asks for confirmation (GUI), so everything after "run -all" never executes and no
#    coverage report is produced. With "stop" the simulator stays loaded after $finish and
#    this script continues on to the coverage commands below.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop +UVM_TESTNAME=Demapper_MBRX_base_test

run 0
# do wave.do
add wave -position insertpoint  \
sim:/tb_top/dut/CLK \
sim:/tb_top/dut/LCLK \
sim:/tb_top/dut/R_RST_n \
sim:/tb_top/dut/L_RST_n \
sim:/tb_top/dut/Ip_Bytes \
sim:/tb_top/dut/Valid_Detected \
sim:/tb_top/dut/width_degrade_update \
sim:/tb_top/dut/Width_Degrade_reg \
sim:/tb_top/dut/Valid_Frame_Error \
sim:/tb_top/dut/Dete_Succ \
sim:/tb_top/dut/Deser_Done \
sim:/tb_top/dut/LTSM_State \
sim:/tb_top/dut/MB_RX_Done \
sim:/tb_top/dut/pl_data \
sim:/tb_top/dut/pl_error \
sim:/tb_top/dut/pl_valid \
sim:/tb_top/dut/o_full \
sim:/tb_top/dut/o_empty \
sim:/tb_top/dut/WR_EN \
sim:/tb_top/dut/WR_DATA \
sim:/tb_top/dut/Control_Module_EN \
sim:/tb_top/dut/Valid_Frame_Error_SYNC \
sim:/tb_top/dut/Dete_Succ_SYNC \
sim:/tb_top/dut/alarm \
sim:/tb_top/dut/event_in
add wave -position insertpoint  \
sim:/tb_top/dut/u_Async_FIFO/u_fifo_mem/FIFO_MEM
run -all

# ==============================================================================
# COVERAGE REPORTING (DUT ONLY, SUMMARY IN TERMINAL, DETAIL TO FILE)
# ==============================================================================
coverage save Demapper_MBRX_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY"
echo "=================================================="
coverage report -du=work.Demapper_MBRX -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

# Detailed breakdown to file: DUT code coverage first, then covergroups appended
coverage report -output coverage_detailed_report.txt -details -du=work.Demapper_MBRX -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"

# Uncomment for batch runs (vsim -c -do run.do) so the simulator closes when done
# quit -f
