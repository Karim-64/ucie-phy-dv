`timescale 1ns/1ps
package Enable_Generator_MBRX_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter NUM_LANES = 16;
  parameter FRAME_LENGTH = 8;

  // LTSM state encodings (5-bit UCIe MB_RX state opcodes)
  localparam logic [4:0] _RESET                    = 5'b00000;
  localparam logic [4:0] _SBINIT                   = 5'b00001;
  localparam logic [4:0] _MBINIT_PARAM             = 5'b00010;
  localparam logic [4:0] _MBINIT_CAL               = 5'b00011;
  localparam logic [4:0] _MBINIT_REPAIRCLK         = 5'b00100;
  localparam logic [4:0] _MBINIT_REPAIRVAL         = 5'b00101;
  localparam logic [4:0] _MBINIT_REVERSALMB        = 5'b00110;
  localparam logic [4:0] _MBINIT_REPAIRMB          = 5'b00111;
  localparam logic [4:0] _MBTRAIN_VALVREF          = 5'b01000;
  localparam logic [4:0] _MBTRAIN_DATAVREF         = 5'b01001;
  localparam logic [4:0] _MBTRAIN_SPEEDIDLE        = 5'b01010;
  localparam logic [4:0] _MBTRAIN_TXSELFCAL        = 5'b01011;
  localparam logic [4:0] _MBTRAIN_RXCLKCAL         = 5'b01100;
  localparam logic [4:0] _MBTRAIN_VALTRAINCENTER   = 5'b01101;
  localparam logic [4:0] _MBTRAIN_VALTRAINVREF     = 5'b01110;
  localparam logic [4:0] _MBTRAIN_DATATRAINCENTER1 = 5'b01111;
  localparam logic [4:0] _MBTRAIN_DATATRAINVREF    = 5'b10000;
  localparam logic [4:0] _MBTRAIN_RXDESKEW         = 5'b10001;
  localparam logic [4:0] _MBTRAIN_DATATRAINCENTER2 = 5'b10010;
  localparam logic [4:0] _MBTRAIN_LINKSPEED        = 5'b10011;
  localparam logic [4:0] _MBTRAIN_REPAIR           = 5'b10100;
  localparam logic [4:0] _LINKINIT                 = 5'b10101;
  localparam logic [4:0] _ACTIVE                   = 5'b10110;
  localparam logic [4:0] _PHYRETRAIN               = 5'b10111;
  localparam logic [4:0] _TRAINERROR               = 5'b11000;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/Enable_Generator_MBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Enable_Generator_MBRX_agt_cfg_obj.svh"
  `include "cfg_obj/Enable_Generator_MBRX_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/Enable_Generator_MBRX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/Enable_Generator_MBRX_sequencer.svh"

  // Sequences (Base + VPlan scenarios)
  `include "sequences/Enable_Generator_MBRX_base_sequence.svh"
  `include "sequences/eg_async_reset_seq.svh"
  `include "sequences/eg_protocol_reset_seq.svh"
  `include "sequences/eg_all_states_sweep_seq.svh"
  `include "sequences/eg_unarmed_valid_seq.svh"
  `include "sequences/eg_premature_state_change_seq.svh"
  `include "sequences/eg_active_b2b_seq.svh"
  `include "sequences/eg_cycle0_active_entry_seq.svh"
  `include "sequences/eg_cross_state_arm_leak_seq.svh"
  `include "sequences/eg_vchk_isolation_seq.svh"
  `include "sequences/eg_mid_window_abort_seq.svh"
  `include "sequences/eg_state_chg_test_resp_seq.svh"
  `include "sequences/eg_width_degrade_matrix_seq.svh"
  `include "sequences/eg_cross_domain_term_seq.svh"
  `include "sequences/eg_same_cycle_tr_valid_seq.svh"
  `include "sequences/eg_bringup_term_valid_seq.svh"
  `include "sequences/eg_valid_framing_robust_seq.svh"
  `include "sequences/eg_full_ucie_lifecycle_seq.svh"
  `include "sequences/eg_random_stress_seq.svh"

  // UVM Components (bottom-up)
  `include "components/Enable_Generator_MBRX_driver.svh"
  `include "components/Enable_Generator_MBRX_monitor.svh"
  `include "components/Enable_Generator_MBRX_agent.svh"

  `include "components/Enable_Generator_MBRX_scoreboard.svh"
  `include "components/Enable_Generator_MBRX_subscriber.svh"
  `include "components/Enable_Generator_MBRX_environment.svh"

  // Tests (Base Test + VPlan scenarios)
  `include "components/Enable_Generator_MBRX_base_test.svh"
  `include "components/tests/eg_async_reset_test.svh"
  `include "components/tests/eg_protocol_reset_test.svh"
  `include "components/tests/eg_all_states_sweep_test.svh"
  `include "components/tests/eg_unarmed_valid_test.svh"
  `include "components/tests/eg_premature_state_change_test.svh"
  `include "components/tests/eg_active_b2b_test.svh"
  `include "components/tests/eg_cycle0_active_entry_test.svh"
  `include "components/tests/eg_cross_state_arm_leak_test.svh"
  `include "components/tests/eg_vchk_isolation_test.svh"
  `include "components/tests/eg_mid_window_abort_test.svh"
  `include "components/tests/eg_state_chg_test_resp_test.svh"
  `include "components/tests/eg_width_degrade_matrix_test.svh"
  `include "components/tests/eg_cross_domain_term_test.svh"
  `include "components/tests/eg_same_cycle_tr_valid_test.svh"
  `include "components/tests/eg_bringup_term_valid_test.svh"
  `include "components/tests/eg_valid_framing_robust_test.svh"
  `include "components/tests/eg_full_ucie_lifecycle_test.svh"
  `include "components/tests/eg_random_stress_test.svh"
endpackage
