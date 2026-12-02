# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# 1. Clock
wave add -group "Clock" /tb_top/mem_if_inst/clk

# 2. DUT Inputs (Driven Signals)
wave add -group "DUT Inputs" /tb_top/mem_if_inst/rst
wave add -group "DUT Inputs" /tb_top/mem_if_inst/cs
wave add -group "DUT Inputs" /tb_top/mem_if_inst/we
wave add -group "DUT Inputs" -radix hex /tb_top/mem_if_inst/addr
wave add -group "DUT Inputs" -radix hex /tb_top/mem_if_inst/data_in

# 3. DUT Outputs (Monitored Signals)
wave add -group "DUT Outputs" -radix hex /tb_top/mem_if_inst/data_out
wave add -group "DUT Outputs" /tb_top/mem_if_inst/valid_out

wave zoom full
