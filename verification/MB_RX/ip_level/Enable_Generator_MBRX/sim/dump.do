# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# 1. Clock
wave add -group "Clock" /tb_top/Enable_Generator_MBRX_if_inst/CLK

# 2. DUT Inputs (Driven Signals)
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/RST_n
wave add -group "DUT Inputs" -radix hex /tb_top/Enable_Generator_MBRX_if_inst/LTSM_State
wave add -group "DUT Inputs" -radix hex /tb_top/Enable_Generator_MBRX_if_inst/Width_Degrade
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Width_Degrade_Update
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Valid
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Comparison_Done
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Valid_Frame_Error
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Detec_succ
wave add -group "DUT Inputs" /tb_top/Enable_Generator_MBRX_if_inst/Test_Resp

# 3. DUT Outputs (Monitored Signals)
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Vchk_EN
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Descr_EN
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Deserializer_EN1
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Deserializer_EN2
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Data_Comparator_EN
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Valid_Detected
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/Comparison_Type
wave add -group "DUT Outputs" /tb_top/Enable_Generator_MBRX_if_inst/LFSR_SEL

wave zoom full
