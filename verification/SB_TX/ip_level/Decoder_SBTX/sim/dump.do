# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# 1. Clock(s)
wave add -group "Clock" /tb_top/clk

# 2. control Interface (control_if)
wave add -group "control Interface (control_if)" /tb_top/control_if/rst_n
wave add -group "control Interface (control_if)" -radix hex /tb_top/control_if/state
wave add -group "control Interface (control_if)" /tb_top/control_if/progress_stop

# 3. fifo Interface (fifo_if)
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/rd_en
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/empty_flag
wave add -group "fifo Interface (fifo_if)" -radix hex /tb_top/fifo_if/interface_message
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/data_marker_out
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/reg_acc_marker_out
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/reg_acc_data_marker_out
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/comp_marker_out
wave add -group "fifo Interface (fifo_if)" /tb_top/fifo_if/rd_ack

# 4. uirb Interface (uirb_if)
wave add -group "uirb Interface (uirb_if)" -radix hex /tb_top/uirb_if/uirb_be
wave add -group "uirb Interface (uirb_if)" /tb_top/uirb_if/uirb_wr_en
wave add -group "uirb Interface (uirb_if)" /tb_top/uirb_if/uirb_rd_en
wave add -group "uirb Interface (uirb_if)" -radix hex /tb_top/uirb_if/uirb_addr
wave add -group "uirb Interface (uirb_if)" /tb_top/uirb_if/uirb_done
wave add -group "uirb Interface (uirb_if)" -radix hex /tb_top/uirb_if/uirb_resp
wave add -group "uirb Interface (uirb_if)" -radix hex /tb_top/uirb_if/uirb_data

# 5. pe Interface (pe_if)
wave add -group "pe Interface (pe_if)" /tb_top/pe_if/data_marker
wave add -group "pe Interface (pe_if)" /tb_top/pe_if/comp_marker
wave add -group "pe Interface (pe_if)" /tb_top/pe_if/d2d_en
wave add -group "pe Interface (pe_if)" /tb_top/pe_if/d2d_resend_req

# 6. demux Interface (demux_if)
wave add -group "demux Interface (demux_if)" -radix hex /tb_top/demux_if/sel
wave add -group "demux Interface (demux_if)" -radix hex /tb_top/demux_if/output_message
wave add -group "demux Interface (demux_if)" -radix hex /tb_top/demux_if/dout0
wave add -group "demux Interface (demux_if)" /tb_top/demux_if/credit

wave zoom full
