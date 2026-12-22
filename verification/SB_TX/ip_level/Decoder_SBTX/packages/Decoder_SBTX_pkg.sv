`timescale 1ns/1ps
package Decoder_SBTX_pkg;
  import uvm_pkg::*;
  import packets_pkg::*;
  import Universal_pkg::Remote_Terminated_Request;
  import Universal_pkg::Comp_Status;
  import Universal_pkg::SC;
  import Universal_pkg::UR;
  import Universal_pkg::SRC_ID;
  import Universal_pkg::DST_ID;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter NC = 32;

  // From universal package
  typedef enum logic [2:0] { 
    RESET       = 3'b000,   SBINIT      = 3'b001,
    MBINIT      = 3'b010,   MBTRAIN  = 3'b011,
    LINKINIT    = 3'b100,   ACTIVE      = 3'b101,
    PHYRETRAIN  = 3'b110,   TRAINERROR  = 3'b111
  } LTSM_state_e;

  // ---------------------------------------------------------------------------
  // Configuration Objects (cfg_obj/)
  // ---------------------------------------------------------------------------
  `include "cfg_obj/Decoder_SBTX_control_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_fifo_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_uirb_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_pe_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_demux_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_control_agt_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_fifo_agt_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_uirb_agt_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_pe_agt_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_demux_agt_cfg_obj.svh"
  `include "cfg_obj/Decoder_SBTX_env_cfg_obj.svh"

  // ---------------------------------------------------------------------------
  // Sequence Items
  // ---------------------------------------------------------------------------
  `include "sequences/sequence_items/Decoder_SBTX_control_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_uirb_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_fifo_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_pe_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_demux_sequence_item.svh"

  // ---------------------------------------------------------------------------
  // Sequencers
  // ---------------------------------------------------------------------------
  `include "components/control_agent/Decoder_SBTX_control_sequencer.svh"
  `include "components/fifo_agent/Decoder_SBTX_fifo_sequencer.svh"
  `include "components/uirb_agent/Decoder_SBTX_uirb_sequencer.svh"
  `include "components/pe_agent/Decoder_SBTX_pe_sequencer.svh"
  `include "components/Decoder_SBTX_vseqr.svh"

  // ---------------------------------------------------------------------------
  // Drivers & Monitors
  // ---------------------------------------------------------------------------
  `include "components/control_agent/Decoder_SBTX_control_driver.svh"
  `include "components/control_agent/Decoder_SBTX_control_monitor.svh"
  `include "components/fifo_agent/Decoder_SBTX_fifo_driver.svh"
  `include "components/fifo_agent/Decoder_SBTX_fifo_monitor.svh"
  `include "components/uirb_agent/Decoder_SBTX_uirb_driver.svh"
  `include "components/uirb_agent/Decoder_SBTX_uirb_monitor.svh"
  `include "components/pe_agent/Decoder_SBTX_pe_driver.svh"
  `include "components/pe_agent/Decoder_SBTX_pe_monitor.svh"
  `include "components/demux_agent/Decoder_SBTX_demux_monitor.svh"

  // ---------------------------------------------------------------------------
  // Agents
  // ---------------------------------------------------------------------------
  `include "components/control_agent/Decoder_SBTX_control_agent.svh"
  `include "components/fifo_agent/Decoder_SBTX_fifo_agent.svh"
  `include "components/uirb_agent/Decoder_SBTX_uirb_agent.svh"
  `include "components/pe_agent/Decoder_SBTX_pe_agent.svh"
  `include "components/demux_agent/Decoder_SBTX_demux_agent.svh"

  // ---------------------------------------------------------------------------
  // Sequences
  // ---------------------------------------------------------------------------
  `include "sequences/control_seqs/Decoder_SBTX_control_base_seq.svh"
  `include "sequences/control_seqs/Decoder_SBTX_control_sanity_seq.svh"
  `include "sequences/control_seqs/Decoder_SBTX_control_active_seq.svh"
  `include "sequences/control_seqs/Decoder_SBTX_control_non_active_seq.svh"
  `include "sequences/control_seqs/Decoder_SBTX_control_progress_stop_seq.svh"
  `include "sequences/control_seqs/Decoder_SBTX_control_mid_reset_seq.svh"

  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_base_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_sanity_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_local_rar_read_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_local_rar_write_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_active_d2d_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_non_active_remote_rar_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_non_active_discard_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_mixed_stream_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_reset_target_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_local_rar_mixed_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_4pkt_bundle_seq.svh"
  `include "sequences/fifo_seqs/Decoder_SBTX_fifo_burst_stream_seq.svh"

  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_base_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_sanity_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_reactive_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_idle_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_slow_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_variable_latency_seq.svh"

  `include "sequences/pe_seqs/Decoder_SBTX_pe_base_seq.svh"
  `include "sequences/pe_seqs/Decoder_SBTX_pe_sanity_seq.svh"
  `include "sequences/pe_seqs/Decoder_SBTX_pe_grant_seq.svh"
  `include "sequences/pe_seqs/Decoder_SBTX_pe_random_bp_seq.svh"
  `include "sequences/pe_seqs/Decoder_SBTX_pe_hold_seq.svh"
  `include "sequences/pe_seqs/Decoder_SBTX_pe_backpressure_seq.svh"

  `include "sequences/vseqs/Decoder_SBTX_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_sanity_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_local_rar_read_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_local_rar_write_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_active_d2d_forward_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_non_active_remote_rar_ur_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_non_active_discard_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_progress_stop_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_mid_reset_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_pe_backpressure_retry_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_uirb_variable_latency_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_all_ltsm_states_vseq.svh"
  `include "sequences/vseqs/Decoder_SBTX_back_to_back_streaming_vseq.svh"

  // ---------------------------------------------------------------------------
  // Scoreboard, Coverage Collector, Environment
  // ---------------------------------------------------------------------------
  `include "components/Decoder_SBTX_scoreboard.svh"
  `include "components/Decoder_SBTX_coverage.svh"
  `include "components/Decoder_SBTX_environment.svh"

  // ---------------------------------------------------------------------------
  // Tests
  // ---------------------------------------------------------------------------
  `include "components/tests/Decoder_SBTX_base_test.svh"
  `include "components/tests/Decoder_SBTX_sanity_test.svh"
  `include "components/tests/Decoder_SBTX_local_rar_read_test.svh"
  `include "components/tests/Decoder_SBTX_local_rar_write_test.svh"
  `include "components/tests/Decoder_SBTX_active_d2d_forward_test.svh"
  `include "components/tests/Decoder_SBTX_non_active_remote_rar_ur_test.svh"
  `include "components/tests/Decoder_SBTX_non_active_discard_test.svh"
  `include "components/tests/Decoder_SBTX_progress_stop_test.svh"
  `include "components/tests/Decoder_SBTX_mid_reset_test.svh"
  `include "components/tests/Decoder_SBTX_pe_backpressure_retry_test.svh"
  `include "components/tests/Decoder_SBTX_uirb_variable_latency_test.svh"
  `include "components/tests/Decoder_SBTX_all_ltsm_states_test.svh"
  `include "components/tests/Decoder_SBTX_back_to_back_streaming_test.svh"

endpackage : Decoder_SBTX_pkg
