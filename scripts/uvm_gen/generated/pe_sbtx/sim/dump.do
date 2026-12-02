# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# 1. Clock
wave add -group "Clock" /tb_top/CLK

# 2. D2D Interface (d2d_if)
wave add -group "D2D Interface (d2d_if)" /tb_top/d2d_if/rst_n
wave add -group "D2D Interface (d2d_if)" /tb_top/d2d_if/en
wave add -group "D2D Interface (d2d_if)" /tb_top/d2d_if/data_marker
wave add -group "D2D Interface (d2d_if)" /tb_top/d2d_if/comp_marker
wave add -group "D2D Interface (d2d_if)" -radix hex /tb_top/d2d_if/data
wave add -group "D2D Interface (d2d_if)" /tb_top/d2d_if/resend_req

# 3. PHY Interface (phy_if)
wave add -group "PHY Interface (phy_if)" /tb_top/phy_if/rst_n
wave add -group "PHY Interface (phy_if)" /tb_top/phy_if/en
wave add -group "PHY Interface (phy_if)" /tb_top/phy_if/data_marker
wave add -group "PHY Interface (phy_if)" /tb_top/phy_if/comp_marker
wave add -group "PHY Interface (phy_if)" -radix hex /tb_top/phy_if/data
wave add -group "PHY Interface (phy_if)" /tb_top/phy_if/resend_req

# 4. FIFO Interface (fifo_if)
wave add -group "FIFO Interface (fifo_if)" /tb_top/fifo_if/fifo_wr
wave add -group "FIFO Interface (fifo_if)" -radix hex /tb_top/fifo_if/fifo_data
wave add -group "FIFO Interface (fifo_if)" /tb_top/fifo_if/data_marker
wave add -group "FIFO Interface (fifo_if)" /tb_top/fifo_if/d2d_phy_marker
wave add -group "FIFO Interface (fifo_if)" /tb_top/fifo_if/comp_marker

wave zoom full
