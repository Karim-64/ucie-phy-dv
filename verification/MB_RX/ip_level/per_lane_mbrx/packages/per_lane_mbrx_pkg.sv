`timescale 1ns/1ps
package per_lane_mbrx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter NUM_LANES               = 16;
  parameter WIDTH_DEGRADE_LENGTH    = 3;
  parameter ERROR_THRESHOLD_LENGTH  = 16;
  parameter CHUNK_LENGTH            = 3;
  parameter W_D_SIZE                = 128;

  parameter Least_Sig_Lanes         = 3'b001;
  parameter Most_Sig_Lanes          = 3'b010;
  parameter All_Lanes               = 3'b011;

  parameter Valid_Frame             = 8'b00001111;
  parameter Cons_Iterations         = 16;
  parameter Total_Iterations        = 128;

  parameter Suff_Frames             = 16;
  parameter Iteration_Count_Lane_ID = 128;
  parameter Iteration_Count_LFSR    = 4096;
  parameter Pattern_Length          = 16;

  typedef enum bit [4:0] {
    _RESET                    = 5'b00000,
    _SBINIT                   = 5'b00001,
    _MBINIT_PARAM             = 5'b00010,
    _MBINIT_CAL               = 5'b00011,
    _MBINIT_REPAIRCLK         = 5'b00100,
    _MBINIT_REPAIRVAL         = 5'b00101,
    _MBINIT_REVERSALMB        = 5'b00110,
    _MBINIT_REPAIRMB          = 5'b00111,
    _MBTRAIN_VALVREF          = 5'b01000,
    _MBTRAIN_DATAVREF         = 5'b01001,
    _MBTRAIN_SPEEDIDLE        = 5'b01010,
    _MBTRAIN_TXSELFCAL        = 5'b01011,
    _MBTRAIN_RXCLKCAL         = 5'b01100,
    _MBTRAIN_VALTRAINCENTER   = 5'b01101,
    _MBTRAIN_VALTRAINVREF     = 5'b01110,
    _MBTRAIN_DATATRAINCENTER1 = 5'b01111,
    _MBTRAIN_DATATRAINVREF    = 5'b10000,
    _MBTRAIN_RXDESKEW         = 5'b10001,
    _MBTRAIN_DATATRAINCENTER2 = 5'b10010,
    _MBTRAIN_LINKSPEED        = 5'b10011,
    _MBTRAIN_REPAIR           = 5'b10100,
    _LINKINIT                 = 5'b10101,
    _ACTIVE                   = 5'b10110,
    _PHYRETRAIN               = 5'b10111,
    _TRAINERROR               = 5'b11000
  } LTSM_states;

  localparam LTSM_states RESET = _RESET;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/per_lane_mbrx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/per_lane_mbrx_agt_cfg_obj.svh"
  `include "cfg_obj/per_lane_mbrx_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/per_lane_mbrx_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/per_lane_mbrx_sequencer.svh"

  // Sequences
  `include "sequences/per_lane_mbrx_base_sequence.svh"
  `include "sequences/per_lane_mbrx_rst_sequence.svh"
  `include "sequences/per_lane_mbrx_lfsr_sequence.svh"
  `include "sequences/per_lane_mbrx_lane_id_sequence.svh"
  `include "sequences/per_lane_mbrx_threshold_sweep_sequence.svh"
  `include "sequences/per_lane_mbrx_corner_cases_sequence.svh"
  `include "sequences/per_lane_mbrx_b2b_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/per_lane_mbrx_driver.svh"
  `include "components/per_lane_mbrx_monitor.svh"
  `include "components/per_lane_mbrx_agent.svh"

  `include "components/per_lane_mbrx_scoreboard.svh"
  `include "components/per_lane_mbrx_subscriber.svh"
  `include "components/per_lane_mbrx_environment.svh"

  // Tests
  `include "components/per_lane_mbrx_base_test.svh"
  `include "components/per_lane_mbrx_rst_test.svh"
  `include "components/per_lane_mbrx_lfsr_test.svh"
  `include "components/per_lane_mbrx_lfsr_all_lanes_test.svh"
  `include "components/per_lane_mbrx_lfsr_lsb_lanes_test.svh"
  `include "components/per_lane_mbrx_lfsr_msb_lanes_test.svh"
  `include "components/per_lane_mbrx_lane_id_test.svh"
  `include "components/per_lane_mbrx_lane_id_all_lanes_test.svh"
  `include "components/per_lane_mbrx_lane_id_lsb_lanes_test.svh"
  `include "components/per_lane_mbrx_lane_id_msb_lanes_test.svh"
  `include "components/per_lane_mbrx_threshold_sweep_test.svh"
  `include "components/per_lane_mbrx_corner_cases_test.svh"
  `include "components/per_lane_mbrx_b2b_test.svh"
endpackage
