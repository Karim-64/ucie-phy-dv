# ==============================================================================
# QuestaSim Compilation File List (compile.f) for MB_RX Top-Level UVM Skeleton
# Paths are relative to verification/MB_RX/top_level/sim/
# ==============================================================================

# Include search directories (top_level + reused IP-level roots)
+incdir+..
+incdir+../../ip_level/Enable_Generator_MBRX
+incdir+../../ip_level/per_lane_mbrx
+incdir+../../ip_level/Valid_Checker_MBRX
+incdir+../../ip_level/All_Lanes_LFSR_MBRX
+incdir+../../ip_level/all_lanes_deserializers_mbrx
+incdir+../../ip_level/Demapper_MBRX
+incdir+../../ip_level/data_sync_ra_mbrx

# ==============================================================================
# 1. Shared RTL Package & Fixed MB_RX RTL Files (from ip_level/*/RTL/)
# ==============================================================================
../../../../rtl/pkg/Universal_pkg.sv
../../ip_level/Demapper_MBRX/RTL/BIT_SYNC_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/Pulse_Synch_MBRX.sv
../../ip_level/data_sync_ra_mbrx/RTL/Data_Sync_RA_MBRX.sv
../../../../rtl/mb/rx/MUX_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/Timer_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/fifo_mem_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/fifo_RD_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/fifo_WR_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/Async_FIFO_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/WR_Control_MBRX.sv
../../ip_level/Demapper_MBRX/RTL/Demapper_MBRX.sv
../../ip_level/all_lanes_deserializers_mbrx/RTL/Deserializer_MBRX.sv
../../ip_level/all_lanes_deserializers_mbrx/RTL/All_Lanes_Deserializers_MBRX.sv
../../ip_level/All_Lanes_LFSR_MBRX/RTL/All_Lanes_LFSR_MBRX.sv
../../../../rtl/mb/rx/Per_Lane_ID_MBRX.sv
../../ip_level/per_lane_mbrx/RTL/Per_Lane_MBRX.sv
../../ip_level/Valid_Checker_MBRX/RTL/Valid_Checker_MBRX.sv
../../ip_level/Enable_Generator_MBRX/RTL/Enable_Generator_MBRX.sv
../RTL/MB_RX_ports.sv

# ==============================================================================
# 2. Reused Leaf UVM Interfaces & Packages (Zero Modifications to ip_level/)
#    Note: toggle_synchronizer_slow_* classes are bundled inside Demapper_MBRX_pkg,
#    so standalone toggle_synchronizer_pkg.sv is intentionally excluded.
# ==============================================================================

# 2.1 Enable_Generator_MBRX
../../ip_level/Enable_Generator_MBRX/interfaces/Enable_Generator_MBRX_if.sv
../../ip_level/Enable_Generator_MBRX/packages/Enable_Generator_MBRX_pkg.sv

# 2.2 per_lane_mbrx (per_lane_mbrx_if imports per_lane_mbrx_pkg)
../../ip_level/per_lane_mbrx/packages/per_lane_mbrx_pkg.sv
../../ip_level/per_lane_mbrx/interfaces/per_lane_mbrx_if.sv

# 2.3 Valid_Checker_MBRX
../../ip_level/Valid_Checker_MBRX/interfaces/valid_checker_mbrx_vc_if.sv
../../ip_level/Valid_Checker_MBRX/packages/valid_checker_mbrx_pkg.sv

# 2.4 All_Lanes_LFSR_MBRX
../../ip_level/All_Lanes_LFSR_MBRX/interfaces/All_Lanes_LFSR_MBRX_if.sv
../../ip_level/All_Lanes_LFSR_MBRX/packages/All_Lanes_LFSR_MBRX_pkg.sv

# 2.5 all_lanes_deserializers_mbrx
../../ip_level/all_lanes_deserializers_mbrx/packages/all_lanes_deserializers_mbrx_pkg.sv
../../ip_level/all_lanes_deserializers_mbrx/interfaces/all_lanes_deserializers_mbrx_if.sv

# 2.6 Demapper_MBRX (interfaces required by Demapper_MBRX_pkg + bundled toggle_sync)
../../ip_level/Demapper_MBRX/interfaces/Demapper_MBRX_mb_in_if.sv
../../ip_level/Demapper_MBRX/interfaces/Demapper_MBRX_lclk_out_if.sv
../../ip_level/Demapper_MBRX/interfaces/async_fifo_interfaces/async_fifo_mbrx_if.sv
../../ip_level/Demapper_MBRX/interfaces/timer_interfaces/Timer_MBRX_if.sv
../../ip_level/Demapper_MBRX/interfaces/wr_control_interfaces/wr_control_if.sv
../../ip_level/Demapper_MBRX/interfaces/toggle_sync_interfaces/toggle_synchronizer_fast_if.sv
../../ip_level/Demapper_MBRX/interfaces/toggle_sync_interfaces/toggle_synchronizer_slow_if.sv
../../ip_level/Demapper_MBRX/packages/Demapper_MBRX_pkg.sv

# 2.7 data_sync_ra_mbrx
../../ip_level/data_sync_ra_mbrx/packages/data_sync_ra_mbrx_pkg.sv
../../ip_level/data_sync_ra_mbrx/interfaces/data_sync_ra_mbrx_if.sv

# ==============================================================================
# 3. MB_RX Top-Level Interfaces, Package, SVA, and Testbench
# ==============================================================================
../interfaces/mbrx_top_err_thresh_faulty_if.sv
../packages/mbrx_top_pkg.sv
../sva/mbrx_top_sva.sv
../tb/tb_top.sv
