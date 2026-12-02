`timescale 1ns/1ps
package valid_checker_mbrx_pkg;
  import uvm_pkg::*;
  import Universal_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter FRAME_LENGTH = 8;

  // ---------------------------------------------------------------------------
  // Configuration Objects (cfg_obj/)
  // ---------------------------------------------------------------------------
  `include "cfg_obj/valid_checker_mbrx_VC_drv_mon_cfg_obj.svh"
  `include "cfg_obj/valid_checker_mbrx_VC_agt_cfg_obj.svh"
  `include "cfg_obj/valid_checker_mbrx_env_cfg_obj.svh"

  // ---------------------------------------------------------------------------
  // Sequence Items
  // ---------------------------------------------------------------------------
  `include "sequences/sequence_items/valid_checker_mbrx_VC_sequence_item.svh"

  // ---------------------------------------------------------------------------
  // Sequencers
  // ---------------------------------------------------------------------------
  `include "components/VC_agent/valid_checker_mbrx_VC_sequencer.svh"
  `include "components/valid_checker_mbrx_vseqr.svh"

  // ---------------------------------------------------------------------------
  // Drivers & Monitors
  // ---------------------------------------------------------------------------
  `include "components/VC_agent/valid_checker_mbrx_VC_driver.svh"
  `include "components/VC_agent/valid_checker_mbrx_VC_monitor.svh"

  // ---------------------------------------------------------------------------
  // Agents
  // ---------------------------------------------------------------------------
  `include "components/VC_agent/valid_checker_mbrx_VC_agent.svh"

  // ---------------------------------------------------------------------------
  // Sequences
  // ---------------------------------------------------------------------------
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_base_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_rst_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_active_chunk_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_active_enable_then_drop_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_width_degrade_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_repairval_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_mbtrain_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_enable_rst_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_state_change_seq.svh"
  `include "sequences/VC_seqs/valid_checker_mbrx_VC_random_seq.svh"
  `include "sequences/valid_checker_mbrx_vseq.svh"

  // ---------------------------------------------------------------------------
  // Scoreboard, Coverage Collector, Environment
  // ---------------------------------------------------------------------------
  `include "components/valid_checker_mbrx_scoreboard.svh"
  `include "components/valid_checker_mbrx_coverage.svh"
  `include "components/valid_checker_mbrx_environment.svh"

  // ---------------------------------------------------------------------------
  // Base Test
  // ---------------------------------------------------------------------------
  `include "components/valid_checker_mbrx_base_test.svh"

endpackage : valid_checker_mbrx_pkg
