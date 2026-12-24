# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# 1. Clock(s)
wave add -group "Clock" /tb_top/LCLK
wave add -group "Clock" /tb_top/SBCLK

# 2. ctrl Interface (ctrl_if)
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/RST_n
wave add -group "ctrl Interface (ctrl_if)" -radix hex /tb_top/ctrl_if/State
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/Send_Pattern
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/Progress_Stop
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/pl_cfg_crd
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/UIE
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/PHY_Resend_Req
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/Pattern_Done_Synch
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/Ser_Done
wave add -group "ctrl Interface (ctrl_if)" /tb_top/ctrl_if/Comp_Vld
wave add -group "ctrl Interface (ctrl_if)" -radix hex /tb_top/ctrl_if/Completion_Message

# 3. sbrx_sbinit Interface (sbrx_if)
wave add -group "sbrx_sbinit Interface (sbrx_if)" /tb_top/sbrx_if/SB_RST_n
wave add -group "sbrx_sbinit Interface (sbrx_if)" /tb_top/sbrx_if/Pattern_Detected
wave add -group "sbrx_sbinit Interface (sbrx_if)" /tb_top/sbrx_if/Pattern_Done

# 4. sb_serial Interface (sb_serial_if)
wave add -group "sb_serial Interface (sb_serial_if)" /tb_top/sb_serial_if/SBTX_CLK
wave add -group "sb_serial Interface (sb_serial_if)" /tb_top/sb_serial_if/SBTX_DATA

wave zoom full
