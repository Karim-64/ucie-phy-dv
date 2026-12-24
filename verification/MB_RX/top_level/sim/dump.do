# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do) for MB_RX Top-Level
# ==============================================================================

# 1. Clocks & Reset
wave add -group "Clocks & Reset" /tb_top/mbclk
wave add -group "Clocks & Reset" /tb_top/lclk
wave add -group "Clocks & Reset" /tb_top/dut/RST_n

# 2. Mainband & Controller Inputs (mbclk / lclk)
wave add -group "DUT Inputs" /tb_top/dut/RVLD_P
wave add -group "DUT Inputs" -radix hex /tb_top/dut/RD_P
wave add -group "DUT Inputs" -radix hex /tb_top/dut/Opcode_Sync
wave add -group "DUT Inputs" /tb_top/dut/Width_Degrade_Update_Sync
wave add -group "DUT Inputs" -radix hex /tb_top/dut/width_degrade2
wave add -group "DUT Inputs" /tb_top/dut/Test_Resp_mb_Sync
wave add -group "DUT Inputs" -radix hex /tb_top/dut/Error_Threshold

# 3. Top-Level Glue Registers
wave add -group "Top Glue Regs" -radix hex /tb_top/dut/Width_Degrade_reg
wave add -group "Top Glue Regs" -radix hex /tb_top/dut/Error_Threshold_reg

# 4. Controller & RDI Outputs (lclk)
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/detec_succ
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/valid_frame_error
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/Comparison_Done
wave add -group "DUT Outputs (LCLK)" -radix hex /tb_top/dut/faulty_lanes
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/mb_rx_done
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/pl_valid
wave add -group "DUT Outputs (LCLK)" /tb_top/dut/pl_error
wave add -group "DUT Outputs (LCLK)" -radix hex /tb_top/dut/pl_data

wave zoom full
