`timescale 1ns/1ps

package mbrx_top_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared RTL/PHY constants & LTSM_states enum
  import Universal_pkg::*;

  // ===========================================================================
  // Top-Level Transaction-Level Test Lengths & Operation/Event Enums
  // ===========================================================================
  parameter int ACTIVE_ALL_LANES_CYCLES = 32;   // All_Lanes (3'b011): 4 frames * 8 UI
  parameter int ACTIVE_DEGRADED_LANES_CYCLES  = 64;   // Least_Sig_Lanes (3'b001) / Most_Sig_Lanes (3'b010): 8 frames * 8 UI
  parameter int ACTIVE_IDLE_DRAIN_CYCLES = 3;   // Demapper Timer_MBRX NO_OF_CYCLES for mb_rx_done
  parameter int VALID_TRAIN_CYCLES      = 1024; // Total_Iterations (128) * FRAME_LENGTH (8)
  parameter int LANE_ID_TEST_CYCLES     = 2048; // Iteration_Count_Lane_ID (128) * Pattern_Length (16)
  parameter int LFSR_4K_TEST_CYCLES     = 4096; // Iteration_Count_LFSR (4096)

  typedef enum {
    OP_NONE,
    OP_ACTIVE_ALL_LANES,   // _ACTIVE with All_Lanes (32 cycles)
    OP_ACTIVE_LS_LANES,    // _ACTIVE with Least_Sig_Lanes (64 cycles)
    OP_ACTIVE_MS_LANES,    // _ACTIVE with Most_Sig_Lanes  (64 cycles)
    OP_VALID_REPAIRVAL,    // _MBINIT_REPAIRVAL (1024 cycles)
    OP_VALID_MBTRAIN,      // _MBTRAIN_VALVREF / VALTRAINCENTER / VALTRAINVREF (1024 cycles)
    OP_LANE_ID_TEST,       // _MBINIT_REVERSALMB / _MBINIT_REPAIRMB (2048 cycles)
    OP_LFSR_4K_TEST,       // _MBTRAIN_DATA* / RXDESKEW / LINKSPEED / REPAIR (4096 cycles)
    OP_IDLE_DRAIN          // _ACTIVE idle drain expecting mb_rx_done
  } mbrx_op_e;

  // Explicit collision-free imports from reused leaf UVM packages
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_sequence_item;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_agt_cfg_obj;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_sequencer;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_driver;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_monitor;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_agent;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_scoreboard;
  import Enable_Generator_MBRX_pkg::Enable_Generator_MBRX_subscriber;

  import per_lane_mbrx_pkg::per_lane_mbrx_sequence_item;
  import per_lane_mbrx_pkg::per_lane_mbrx_agt_cfg_obj;
  import per_lane_mbrx_pkg::per_lane_mbrx_sequencer;
  import per_lane_mbrx_pkg::per_lane_mbrx_driver;
  import per_lane_mbrx_pkg::per_lane_mbrx_monitor;
  import per_lane_mbrx_pkg::per_lane_mbrx_agent;
  import per_lane_mbrx_pkg::per_lane_mbrx_scoreboard;
  import per_lane_mbrx_pkg::per_lane_mbrx_subscriber;

  import valid_checker_mbrx_pkg::valid_checker_mbrx_VC_sequence_item;
  import valid_checker_mbrx_pkg::valid_checker_mbrx_VC_agt_cfg_obj;
  import valid_checker_mbrx_pkg::valid_checker_mbrx_VC_monitor;
  import valid_checker_mbrx_pkg::valid_checker_mbrx_VC_agent;
  import valid_checker_mbrx_pkg::valid_checker_mbrx_scoreboard;
  import valid_checker_mbrx_pkg::valid_checker_mbrx_coverage;

  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_sequence_item;
  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_agt_cfg_obj;
  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_monitor;
  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_agent;
  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_scoreboard;
  import All_Lanes_LFSR_MBRX_pkg::All_Lanes_LFSR_MBRX_subscriber;

  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_sequence_item;
  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_agt_cfg_obj;
  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_monitor;
  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_agent;
  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_scoreboard;
  import all_lanes_deserializers_mbrx_pkg::all_lanes_deserializers_mbrx_subscriber;

  // Demapper_MBRX_pkg already bundles toggle_synchronizer_slow_* classes
  import Demapper_MBRX_pkg::Demapper_MBRX_MB_sequence_item;
  import Demapper_MBRX_pkg::Demapper_MBRX_LCLK_sequence_item;
  import Demapper_MBRX_pkg::Demapper_MBRX_LCLK_agt_cfg_obj;
  import Demapper_MBRX_pkg::Demapper_MBRX_LCLK_drv_mon_cfg_obj;
  import Demapper_MBRX_pkg::Demapper_MBRX_LCLK_monitor;
  import Demapper_MBRX_pkg::Demapper_MBRX_LCLK_sequencer;
  import Demapper_MBRX_pkg::Demapper_MBRX_scoreboard;
  import Demapper_MBRX_pkg::Demapper_MBRX_coverage;
  import Demapper_MBRX_pkg::toggle_synchronizer_slow_sequence_item;
  import Demapper_MBRX_pkg::toggle_synchronizer_slow_agt_cfg_obj;
  import Demapper_MBRX_pkg::toggle_synchronizer_slow_drv_mon_cfg_obj;
  import Demapper_MBRX_pkg::toggle_synchronizer_slow_monitor;
  import Demapper_MBRX_pkg::toggle_synchronizer_slow_sequencer;

  import data_sync_ra_mbrx_pkg::data_sync_ra_mbrx_sequence_item;
  import data_sync_ra_mbrx_pkg::data_sync_ra_mbrx_agt_cfg_obj;
  import data_sync_ra_mbrx_pkg::data_sync_ra_mbrx_drv_mon_cfg_obj;
  import data_sync_ra_mbrx_pkg::data_sync_ra_mbrx_slow_monitor;
  import data_sync_ra_mbrx_pkg::data_sync_ra_mbrx_sequencer;

  // 1. Top-level Config Objects
  `include "cfg_obj/mbrx_top_err_thresh_drv_mon_cfg_obj.svh"
  `include "cfg_obj/mbrx_top_err_thresh_agt_cfg_obj.svh"
  `include "cfg_obj/mbrx_top_env_cfg_obj.svh"
  `include "cfg_obj/mbrx_top_vseq_cfg.svh"

  // 2. Top-level Sequence Items
  `include "sequences/sequence_items/mbrx_top_err_thresh_seq_item.svh"
  `include "sequences/sequence_items/mbrx_top_in_seq_item.svh"
  `include "sequences/sequence_items/mbrx_top_out_seq_item.svh"

  // 3. Same-Cycle Reactive UVM Driver & Monitor Factory Overrides (zero edits to ip_level/)
  `include "components/same_cycle_overrides/mbrx_top_en_gen_sc_driver.svh"
  `include "components/same_cycle_overrides/mbrx_top_en_gen_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_per_lane_sc_driver.svh"
  `include "components/same_cycle_overrides/mbrx_top_per_lane_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_vchk_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_lfsr_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_deser_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_demapper_lclk_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_toggle_sync_slow_sc_monitor.svh"
  `include "components/same_cycle_overrides/mbrx_top_data_sync_ra_slow_sc_monitor.svh"

  // 4. New Top-level Active & Reactive Agents
  `include "components/err_thresh_agent/mbrx_top_err_thresh_sequencer.svh"
  `include "components/err_thresh_agent/mbrx_top_err_thresh_driver.svh"
  `include "components/err_thresh_agent/mbrx_top_err_thresh_monitor.svh"
  `include "components/err_thresh_agent/mbrx_top_err_thresh_agent.svh"
  `include "components/reactive_agents/mbrx_top_demapper_reactive_agent.svh"
  `include "components/reactive_agents/mbrx_top_toggle_sync_reactive_sequencer.svh"
  `include "components/reactive_agents/mbrx_top_toggle_sync_reactive_agent.svh"
  `include "components/reactive_agents/mbrx_top_data_sync_ra_reactive_agent.svh"

  // 4. All 6 Leaf TLM Assemblers + Top Input & Output TLM Assemblers
  `include "components/assemblers/mbrx_en_gen_tlm_assembler.svh"
  `include "components/assemblers/mbrx_per_lane_tlm_assembler.svh"
  `include "components/assemblers/mbrx_vchk_tlm_assembler.svh"
  `include "components/assemblers/mbrx_lfsr_tlm_assembler.svh"
  `include "components/assemblers/mbrx_deser_tlm_assembler.svh"
  `include "components/assemblers/mbrx_demapper_tlm_assembler.svh"
  `include "components/assemblers/mbrx_top_in_tlm_assembler.svh"
  `include "components/assemblers/mbrx_top_out_tlm_assembler.svh"

  // 5. 6 Reused Leaf Sub-Environment Wrappers
  `include "components/sub_envs/mbrx_en_gen_sub_env.svh"
  `include "components/sub_envs/mbrx_per_lane_sub_env.svh"
  `include "components/sub_envs/mbrx_vchk_sub_env.svh"
  `include "components/sub_envs/mbrx_lfsr_sub_env.svh"
  `include "components/sub_envs/mbrx_deser_sub_env.svh"
  `include "components/sub_envs/mbrx_demapper_sub_env.svh"

  // 6. Top-level Virtual Sequencer, Base Sequences, Scoreboard, Coverage, Env, Base Test
  `include "components/mbrx_top_vseqr.svh"
  `include "sequences/en_gen_seqs/mbrx_top_en_gen_base_seq.svh"
  `include "sequences/per_lane_seqs/mbrx_top_per_lane_base_seq.svh"
  `include "sequences/err_thresh_seqs/mbrx_top_err_thresh_base_seq.svh"
  `include "sequences/mbrx_top_vseq.svh"
  `include "components/mbrx_top_scoreboard.svh"
  `include "components/mbrx_top_coverage.svh"
  `include "components/mbrx_top_environment.svh"
  `include "components/mbrx_top_base_test.svh"

  // 7. Section 4.1 Per-Lane ID Tests (TC_PLID_01 .. TC_PLID_05)
  `include "components/tests/mbrx_top_plid_01_diverse_test.svh"
  `include "components/tests/mbrx_top_plid_02_shifted_test.svh"
  `include "components/tests/mbrx_top_plid_03_width_sweep_test.svh"
  `include "components/tests/mbrx_top_plid_04_mid_width_upd_test.svh"
  `include "components/tests/mbrx_top_plid_05_width_no_upd_test.svh"

endpackage : mbrx_top_pkg
