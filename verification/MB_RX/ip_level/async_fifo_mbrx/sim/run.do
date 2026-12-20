# Run from the sim directory: vsim -c -do run.do

vlib work

# 1. Compile RTL (MB-RX asynchronous FIFO)
vlog -sv ../RTL/BIT_SYNC_MBRX.sv \
         ../RTL/fifo_mem_MBRX.sv \
         ../RTL/fifo_RD_MBRX.sv \
         ../RTL/fifo_WR_MBRX.sv \
         ../RTL/Async_FIFO_MBRX.sv +cover

# 2. Compile interface BEFORE package (config objects contain virtual interface)
vlog -sv ../interfaces/async_fifo_mbrx_if.sv

# 3. Compile assertions (bound in tb_top)
vlog -sv ../RTL/async_fifo_mbrx_assertions.sv 

# 4. Compile UVM package and testbench top
vlog -sv +incdir+../ ../packages/async_fifo_mbrx_pkg.sv ../tb/tb_top.sv

# 5. Simulate. Change plusargs to exercise different clock ratios/phase.
#    Default write clock half-period = 5 ns, read clock half-period = 7 ns,
#    read clock phase = 0.25 ns.
vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all -onfinish stop \
     +UVM_TESTNAME=async_fifo_mbrx_base_test \
     +W_HALF_NS=2 +R_HALF_NS=16 +R_PHASE_NS=0.25

run 0
coverage exclude -du Async_fifo_MBRX -togglenode {r2w_ptr[0]}
coverage exclude -du Async_fifo_MBRX -togglenode {r_addr[0]}
coverage exclude -du Async_fifo_MBRX -togglenode {r_addr[1]}
coverage exclude -du Async_fifo_MBRX -togglenode {gray_rd_ptr[0]}

coverage exclude -du fifo_rd_MBRX -togglenode {gray_rd_ptr[0]}
coverage exclude -du fifo_rd_MBRX -togglenode i
coverage exclude -du fifo_mem_MBRX -togglenode {r_addr[0]}
coverage exclude -du fifo_mem_MBRX -togglenode {r_addr[1]}
coverage exclude -du fifo_mem_MBRX -togglenode i
coverage exclude -du fifo_mem_MBRX -togglenode j
coverage exclude -du fifo_mem_MBRX -togglenode k

coverage exclude -du fifo_rd_MBRX -togglenode {rd_addr[0]}
coverage exclude -du fifo_rd_MBRX -togglenode {rd_addr[1]}
coverage exclude -du fifo_rd_MBRX -togglenode {rd_ptr[0]}
coverage exclude -du fifo_rd_MBRX -togglenode {rd_ptr[1]}
coverage exclude -du fifo_rd_MBRX -togglenode {rd_ptr_nxt[0]}
coverage exclude -du fifo_rd_MBRX -togglenode {rd_ptr_nxt[1]}

coverage exclude -du BIT_SYNC_MBRX -togglenode {ASYNC[0]}
coverage exclude -du BIT_SYNC_MBRX -togglenode i
coverage exclude -du BIT_SYNC_MBRX -togglenode j
coverage exclude -du BIT_SYNC_MBRX -togglenode {SYNC[0]}

coverage exclude -du fifo_wr_MBRX -togglenode i
coverage exclude -du fifo_wr_MBRX -togglenode {sync_rd_ptr[0]}



add wave -position insertpoint  \
sim:/tb_top/dut/i_w_clk \
sim:/tb_top/dut/i_w_rstn \
sim:/tb_top/dut/i_w_inc \
sim:/tb_top/dut/i_r_clk \
sim:/tb_top/dut/i_r_rstn \
sim:/tb_top/dut/i_r_inc \
sim:/tb_top/dut/i_w_data \
sim:/tb_top/dut/o_r_data \
sim:/tb_top/dut/o_full \
sim:/tb_top/dut/o_empty \
sim:/tb_top/dut/r_addr \
sim:/tb_top/dut/w_addr \
sim:/tb_top/dut/w2r_ptr \
sim:/tb_top/dut/r2w_ptr \
sim:/tb_top/dut/gray_w_ptr \
sim:/tb_top/dut/gray_rd_ptr

run -all



# 6. Coverage
coverage save async_fifo_mbrx_coverage.ucdb

echo "=================================================="
echo ">>> DUT CODE COVERAGE SUMMARY (ALL DESIGN UNITS)"
echo "=================================================="
coverage report -code bcesft -summary

echo "=================================================="
echo ">>> FUNCTIONAL COVERAGE (COVERGROUPS) SUMMARY"
echo "=================================================="
coverage report -cvg -summary

coverage report -output coverage_detailed_report.txt -details -code bcesft
coverage report -output coverage_detailed_report.txt -append -details -cvg

echo ">>> Detailed coverage written to coverage_detailed_report.txt"
# quit -f
