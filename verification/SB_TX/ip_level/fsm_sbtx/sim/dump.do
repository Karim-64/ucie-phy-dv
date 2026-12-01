# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   python regress.py --vis -t <test_name> --seed <N>
# ==============================================================================

# 1. Clock & Reset
wave add -group "Clock & Reset" \
    /tb_top/fsm_sbtx_if_inst/CLK \
    /tb_top/fsm_sbtx_if_inst/RST_n

# 2. DUT FSM State
wave add -group "DUT FSM State" \
    /tb_top/dut/current_state \

# 3. DUT Inputs
wave add -group "DUT Inputs" -radix binary \
    /tb_top/fsm_sbtx_if_inst/OPCODE
wave add -group "DUT Inputs" \
    /tb_top/fsm_sbtx_if_inst/Send_Pattern \
    /tb_top/fsm_sbtx_if_inst/Patt_Recev \
    /tb_top/fsm_sbtx_if_inst/Empty_Flag \
    /tb_top/fsm_sbtx_if_inst/Data_Marker_Out \
    /tb_top/fsm_sbtx_if_inst/alarm_64 \
    /tb_top/fsm_sbtx_if_inst/alarm_32 \
    /tb_top/fsm_sbtx_if_inst/patt_alarm \
    /tb_top/fsm_sbtx_if_inst/alarm_1ms

# 3. DUT Outputs
wave add -group "DUT Outputs" \
    /tb_top/fsm_sbtx_if_inst/Start_1ms \
    /tb_top/fsm_sbtx_if_inst/Patt_Gen_En \
    /tb_top/fsm_sbtx_if_inst/Ser_En \
    /tb_top/fsm_sbtx_if_inst/FIFO_RD \
    /tb_top/fsm_sbtx_if_inst/Out_Reset_Mess \
    /tb_top/fsm_sbtx_if_inst/Patt_Cycle_Done \
    /tb_top/fsm_sbtx_if_inst/Ser_Done

# 4. FIFO BFM
wave add -group "FIFO BFM" \
    /tb_top/fifo_bfm_if_inst/fifo_wr \
    /tb_top/fifo_bfm_if_inst/data_marker_in

wave zoom full
