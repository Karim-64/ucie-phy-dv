`timescale 1ns/1ps
package All_Lanes_LFSR_MBRX_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter LFSR_WIDTH = 23;
  parameter NUM_LANES = 16;

  // Standalone UCIe LTSM state encoding (matches Universal_pkg::LTSM_states)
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

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/All_Lanes_LFSR_MBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/All_Lanes_LFSR_MBRX_agt_cfg_obj.svh"
  `include "cfg_obj/All_Lanes_LFSR_MBRX_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/All_Lanes_LFSR_MBRX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/All_Lanes_LFSR_MBRX_sequencer.svh"

  // Base & Consolidated Test Sequences (covering TC-01 .. TC-26 + boundary cases)
  `include "sequences/All_Lanes_LFSR_MBRX_base_sequence.svh"
  `include "sequences/tc/lfsr_reset_ctrl_seq.svh"
  `include "sequences/tc/lfsr_bypass_seq.svh"
  `include "sequences/tc/lfsr_mbtrain_4k_seq.svh"
  `include "sequences/tc/lfsr_active_seq.svh"
  `include "sequences/tc/lfsr_opcode_corner_seq.svh"
  `include "sequences/tc/lfsr_random_soak_seq.svh"

  // UVM Components (bottom-up)
  `include "components/All_Lanes_LFSR_MBRX_driver.svh"
  `include "components/All_Lanes_LFSR_MBRX_monitor.svh"
  `include "components/All_Lanes_LFSR_MBRX_agent.svh"

  `include "components/All_Lanes_LFSR_MBRX_scoreboard.svh"
  `include "components/All_Lanes_LFSR_MBRX_subscriber.svh"
  `include "components/All_Lanes_LFSR_MBRX_environment.svh"

  // Base Test & Consolidated Test Suite
  `include "components/All_Lanes_LFSR_MBRX_base_test.svh"
  `include "tests/lfsr_reset_ctrl_test.svh"
  `include "tests/lfsr_bypass_test.svh"
  `include "tests/lfsr_mbtrain_4k_test.svh"
  `include "tests/lfsr_active_test.svh"
  `include "tests/lfsr_opcode_corner_test.svh"
  `include "tests/lfsr_random_soak_test.svh"
endpackage
