# ==============================================================================
# Questa Visualizer Wave Setup Script (dump.do)
# ==============================================================================
# Usage (from sim/):
#   visualizer -designfile sim_runs/design.bin \
#              -wavefile sim_runs/<test_name>_seed<N>/waveform.qdb \
#              -do dump.do
# ==============================================================================

# Add all interface signals under tb_top by default.
# Customize with explicit -group / -radix hex entries for your block if desired.
wave add -group "Interface Signals" /tb_top/*_if*/*

wave zoom full
