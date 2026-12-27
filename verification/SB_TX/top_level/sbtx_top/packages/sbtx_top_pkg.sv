`timescale 1ns/1ps
package sbtx_top_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  // TODO: Reconcile and compile ONE canonical packets_pkg.sv (differs across wr_control/fifo/decoder)
  import packets_pkg::*;
  import Universal_pkg::Remote_Terminated_Request;
  import Universal_pkg::Comp_Status;
  import Universal_pkg::SC;
  import Universal_pkg::UR;
  import Universal_pkg::SRC_ID;
  import Universal_pkg::DST_ID;

  // Shared design parameters
  parameter NC         = 32; // bit width of RDI
  parameter FIFO_WIDTH = 64;
  parameter FIFO_DEPTH = 64;
  parameter DATA_WIDTH = 64;

  // Shared constants from Decoder_SBTX_pkg / fsm_sbtx_pkg
  typedef enum logic [2:0] {
    RESET      = 3'b000, 
    SBINIT     = 3'b001,
    MBINIT     = 3'b010,
    MBTRAIN    = 3'b011,
    LINKINIT   = 3'b100,
    ACTIVE     = 3'b101,
    PHYRETRAIN = 3'b110,
    TRAINERROR = 3'b111
  } LTSM_state_e;

  localparam int unsigned PATTERN_CYCLES    = 4;
  localparam int unsigned TIMER_CYCLES      = 8;

  // ---------------------------------------------------------------------------
  // Configuration Objects (cfg_obj/) — bottom-up: drv_mon -> agt -> env
  // ---------------------------------------------------------------------------
  // Top-level new agents
  `include "cfg_obj/sbtx_top_ctrl_drv_mon_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sbrx_sbinit_drv_mon_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sbrx_comp_drv_mon_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sb_serial_drv_mon_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_ctrl_agt_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sbrx_sbinit_agt_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sbrx_comp_agt_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_sb_serial_agt_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_env_cfg_obj.svh"
  `include "cfg_obj/sbtx_top_vseq_cfg.svh"

  // WR_Control_SBTX
  `include "components/sub_envs/WR_Control_SBTX_env/cfg/wr_control_sbtx_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/WR_Control_SBTX_env/cfg/wr_control_sbtx_agt_cfg_obj.svh"
  `include "components/sub_envs/WR_Control_SBTX_env/cfg/wr_control_sbtx_env_cfg_obj.svh"

  // FIFO_SBTX
  `include "components/sub_envs/FIFO_SBTX_env/cfg/fifo_sbtx_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/FIFO_SBTX_env/cfg/fifo_sbtx_agt_cfg_obj.svh"
  `include "components/sub_envs/FIFO_SBTX_env/cfg/fifo_sbtx_env_cfg_obj.svh"
  `include "components/sub_envs/FIFO_SBTX_env/cfg/SBTX_fifo_status.svh"
  SBTX_fifo_status fifo_status = new("fifo_status");

  // Decoder_SBTX
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_control_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_fifo_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_uirb_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_pe_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_demux_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_control_agt_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_fifo_agt_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_uirb_agt_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_pe_agt_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_demux_agt_cfg_obj.svh"
  `include "components/sub_envs/Decoder_SBTX_env/cfg/Decoder_SBTX_env_cfg_obj.svh"

  // Priority_Encoder_SBTX
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_D2D_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_PHY_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_FIFO_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_D2D_agt_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_PHY_agt_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_FIFO_agt_cfg_obj.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/cfg/pe_sbtx_env_cfg_obj.svh"

  // TX_FSM_SBTX
  `include "components/sub_envs/TX_FSM_SBTX_env/cfg/fsm_sbtx_drv_mon_cfg_obj.svh"
  `include "components/sub_envs/TX_FSM_SBTX_env/cfg/fsm_sbtx_agt_cfg_obj.svh"
  `include "components/sub_envs/TX_FSM_SBTX_env/cfg/fsm_sbtx_env_cfg_obj.svh"

  // ---------------------------------------------------------------------------
  // Sequence Items (sequences/sequence_items/)
  // ---------------------------------------------------------------------------
  `include "sequences/sequence_items/sbtx_top_ctrl_sequence_item.svh"
  `include "sequences/sequence_items/sbtx_top_sbrx_sbinit_sequence_item.svh"
  `include "sequences/sequence_items/sbtx_top_sbrx_comp_sequence_item.svh"
  `include "sequences/sequence_items/sbtx_top_sb_serial_sequence_item.svh"

  `include "sequences/sequence_items/wr_control_sbtx_sequence_item.svh"
  `include "sequences/sequence_items/fifo_sbtx_sequence_item.svh"

  `include "sequences/sequence_items/Decoder_SBTX_control_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_uirb_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_fifo_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_pe_sequence_item.svh"
  `include "sequences/sequence_items/Decoder_SBTX_demux_sequence_item.svh"

  `include "sequences/sequence_items/pe_sbtx_D2D_sequence_item.svh"
  `include "sequences/sequence_items/pe_sbtx_PHY_sequence_item.svh"
  `include "sequences/sequence_items/pe_sbtx_FIFO_sequence_item.svh"

  `include "sequences/sequence_items/fsm_sbtx_sequence_item.svh"

  // ---------------------------------------------------------------------------
  // Sequencers
  // ---------------------------------------------------------------------------
  // Top-level new agents
  `include "components/agents/ctrl_agent/sbtx_top_ctrl_sequencer.svh"
  `include "components/agents/sbrx_sbinit_agent/sbtx_top_sbrx_sbinit_sequencer.svh"

  // Sub-env sequencers
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_sequencer.svh"
  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_sequencer.svh"

  `include "components/sub_envs/Decoder_SBTX_env/control_agent/Decoder_SBTX_control_sequencer.svh"
  `include "components/sub_envs/Decoder_SBTX_env/fifo_agent/Decoder_SBTX_fifo_sequencer.svh"
  `include "components/sub_envs/Decoder_SBTX_env/uirb_agent/Decoder_SBTX_uirb_sequencer.svh"
  `include "components/sub_envs/Decoder_SBTX_env/pe_agent/Decoder_SBTX_pe_sequencer.svh"
  `include "components/sub_envs/Decoder_SBTX_env/Decoder_SBTX_vseqr.svh"

  `include "components/sub_envs/Priority_Encoder_SBTX_env/D2D_agent/pe_sbtx_D2D_sequencer.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/PHY_agent/pe_sbtx_PHY_sequencer.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/pe_sbtx_vseqr.svh"

  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_sequencer.svh"
  `include "components/sbtx_top_vseqr.svh"

  // ---------------------------------------------------------------------------
  // Drivers & Monitors
  // ---------------------------------------------------------------------------
  // Top-level new agents
  `include "components/agents/ctrl_agent/sbtx_top_ctrl_driver.svh"
  `include "components/agents/ctrl_agent/sbtx_top_ctrl_monitor.svh"
  `include "components/agents/sbrx_sbinit_agent/sbtx_top_sbrx_sbinit_driver.svh"
  `include "components/agents/sbrx_sbinit_agent/sbtx_top_sbrx_sbinit_monitor.svh"
  `include "components/agents/sbrx_comp_agent/sbtx_top_sbrx_comp_monitor.svh"
  `include "components/agents/sb_serial_agent/sbtx_top_sb_serial_monitor.svh"

  // Sub-env drivers & monitors
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_driver.svh"
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_monitor.svh"

  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_driver.svh"
  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_monitor.svh"

  `include "components/sub_envs/Decoder_SBTX_env/control_agent/Decoder_SBTX_control_driver.svh"
  `include "components/sub_envs/Decoder_SBTX_env/control_agent/Decoder_SBTX_control_monitor.svh"
  `include "components/sub_envs/Decoder_SBTX_env/fifo_agent/Decoder_SBTX_fifo_driver.svh"
  `include "components/sub_envs/Decoder_SBTX_env/fifo_agent/Decoder_SBTX_fifo_monitor.svh"
  `include "components/sub_envs/Decoder_SBTX_env/uirb_agent/Decoder_SBTX_uirb_driver.svh"
  `include "components/sub_envs/Decoder_SBTX_env/uirb_agent/Decoder_SBTX_uirb_monitor.svh"
  `include "components/sub_envs/Decoder_SBTX_env/pe_agent/Decoder_SBTX_pe_driver.svh"
  `include "components/sub_envs/Decoder_SBTX_env/pe_agent/Decoder_SBTX_pe_monitor.svh"
  `include "components/sub_envs/Decoder_SBTX_env/demux_agent/Decoder_SBTX_demux_monitor.svh"

  `include "components/sub_envs/Priority_Encoder_SBTX_env/D2D_agent/pe_sbtx_D2D_driver.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/D2D_agent/pe_sbtx_D2D_monitor.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/PHY_agent/pe_sbtx_PHY_driver.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/PHY_agent/pe_sbtx_PHY_monitor.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/FIFO_agent/pe_sbtx_FIFO_monitor.svh"

  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_driver.svh"
  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_monitor.svh"

  // ---------------------------------------------------------------------------
  // Agents
  // ---------------------------------------------------------------------------
  // Top-level new agents
  `include "components/agents/ctrl_agent/sbtx_top_ctrl_agent.svh"
  `include "components/agents/sbrx_sbinit_agent/sbtx_top_sbrx_sbinit_agent.svh"
  `include "components/agents/sbrx_comp_agent/sbtx_top_sbrx_comp_agent.svh"
  `include "components/agents/sb_serial_agent/sbtx_top_sb_serial_agent.svh"

  // Sub-env agents
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_agent.svh"
  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_agent.svh"

  `include "components/sub_envs/Decoder_SBTX_env/control_agent/Decoder_SBTX_control_agent.svh"
  `include "components/sub_envs/Decoder_SBTX_env/fifo_agent/Decoder_SBTX_fifo_agent.svh"
  `include "components/sub_envs/Decoder_SBTX_env/uirb_agent/Decoder_SBTX_uirb_agent.svh"
  `include "components/sub_envs/Decoder_SBTX_env/pe_agent/Decoder_SBTX_pe_agent.svh"
  `include "components/sub_envs/Decoder_SBTX_env/demux_agent/Decoder_SBTX_demux_agent.svh"

  `include "components/sub_envs/Priority_Encoder_SBTX_env/D2D_agent/pe_sbtx_D2D_agent.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/PHY_agent/pe_sbtx_PHY_agent.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/FIFO_agent/pe_sbtx_FIFO_agent.svh"

  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_agent.svh"

  // ---------------------------------------------------------------------------
  // Sequences
  // ---------------------------------------------------------------------------
  `include "sequences/ctrl_seqs/sbtx_top_ctrl_base_seq.svh"
  `include "sequences/ctrl_seqs/sbtx_top_ctrl_seq_lib.svh"
  `include "sequences/ctrl_seqs/sbtx_top_ctrl_cfg_seq.svh"
  `include "sequences/sbrx_sbinit_seqs/sbtx_top_sbrx_sbinit_base_seq.svh"
  `include "sequences/sbrx_sbinit_seqs/sbtx_top_sbrx_seq_lib.svh"
  `include "sequences/sbrx_sbinit_seqs/sbtx_top_sbrx_cfg_seq.svh"
  `include "sequences/wr_control_seqs/wr_control_sbtx_base_sequence.svh"
  `include "sequences/wr_control_seqs/sbtx_top_d2d_seq_lib.svh"
  `include "sequences/wr_control_seqs/sbtx_top_d2d_cfg_seq.svh"
  `include "sequences/uirb_seqs/Decoder_SBTX_uirb_base_seq.svh"
  `include "sequences/uirb_seqs/sbtx_top_uirb_seq_lib.svh"
  `include "sequences/uirb_seqs/sbtx_top_uirb_reactive_seq.svh"
  `include "sequences/phy_seqs/pe_sbtx_PHY_base_seq.svh"
  `include "sequences/phy_seqs/sbtx_top_phy_seq_lib.svh"
  `include "sequences/phy_seqs/sbtx_top_phy_cfg_seq.svh"
  `include "sequences/sbtx_top_vseq.svh"
  `include "sequences/sbtx_sbinit_full_flow_vseq.svh"
  `include "sequences/sbtx_top_sanity_vseq.svh"

  // ---------------------------------------------------------------------------
  // Sub-Environment Scoreboards, Coverage / Subscribers & Environments
  // ---------------------------------------------------------------------------
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_scoreboard.svh"
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_subscriber.svh"
  `include "components/sub_envs/WR_Control_SBTX_env/wr_control_sbtx_environment.svh"

  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_scoreboard.svh"
  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_subscriber.svh"
  `include "components/sub_envs/FIFO_SBTX_env/fifo_sbtx_environment.svh"

  `include "components/sub_envs/Decoder_SBTX_env/Decoder_SBTX_scoreboard.svh"
  `include "components/sub_envs/Decoder_SBTX_env/Decoder_SBTX_coverage.svh"
  `include "components/sub_envs/Decoder_SBTX_env/Decoder_SBTX_environment.svh"

  `include "components/sub_envs/Priority_Encoder_SBTX_env/pe_sbtx_scoreboard.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/pe_sbtx_coverage.svh"
  `include "components/sub_envs/Priority_Encoder_SBTX_env/pe_sbtx_environment.svh"

  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_scoreboard.svh"
  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_subscriber.svh"
  `include "components/sub_envs/TX_FSM_SBTX_env/fsm_sbtx_environment.svh"

  // ---------------------------------------------------------------------------
  // Top-Level Scoreboard, Coverage Collector, Environment
  // ---------------------------------------------------------------------------
  `include "components/sbtx_top_scoreboard.svh"
  `include "components/sbtx_top_coverage.svh"
  `include "components/sbtx_top_environment.svh"

  // ---------------------------------------------------------------------------
  // Tests
  // ---------------------------------------------------------------------------
  `include "components/tests/sbtx_top_base_test.svh"
  `include "components/tests/sbtx_top_sanity_test.svh"
  `include "components/tests/sbtx_top_rdi_all_opcodes_cr_test.svh"
  `include "components/tests/sbtx_sbinit_full_flow_test.svh"

endpackage : sbtx_top_pkg
