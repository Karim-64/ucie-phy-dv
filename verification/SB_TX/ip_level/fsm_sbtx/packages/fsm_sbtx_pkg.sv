`timescale 1ns/1ps
package fsm_sbtx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters (matching Universal_pkg::LTSM_state for 3-bit TX_FSM_SBTX OPCODE)
  localparam int unsigned PATTERN_CYCLES    = 4;
  localparam int unsigned TIMER_CYCLES      = 8;
  localparam logic [2:0]  OPCODE_RESET      = 3'b000;
  localparam logic [2:0]  OPCODE_SBINIT     = 3'b001;
  localparam logic [2:0]  OPCODE_MBINIT     = 3'b010;
  localparam logic [2:0]  OPCODE_MBTRAIN    = 3'b011;
  localparam logic [2:0]  OPCODE_LINKINIT   = 3'b100;
  localparam logic [2:0]  OPCODE_ACTIVE     = 3'b101;
  localparam logic [2:0]  OPCODE_PHYRETRAIN = 3'b110;
  localparam logic [2:0]  OPCODE_TRAINERROR = 3'b111;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/fsm_sbtx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/fsm_sbtx_agt_cfg_obj.svh"
  `include "cfg_obj/fsm_sbtx_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/fsm_sbtx_sequence_item.svh"

  // UVM Sequencer (needed before sequences using uvm_declare_p_sequencer)
  `include "components/fsm_sbtx_sequencer.svh"

  // Sequences (Base + VPlan T01..T17)
  `include "sequences/fsm_sbtx_base_sequence.svh"
  `include "sequences/sbtx_sanity_bringup_seq.svh"
  `include "sequences/sbtx_async_rst_all_states_seq.svh"
  `include "sequences/sbtx_patt_shortcut_reset_skew_seq.svh"
  `include "sequences/sbtx_patt_recev_in_pattern_off_seq.svh"
  `include "sequences/sbtx_timeout_8ms_fifo_lockout_seq.svh"
  `include "sequences/sbtx_soft_reentry_reset_sbinit_seq.svh"
  `include "sequences/sbtx_patt_alarm_guard_band_seq.svh"
  `include "sequences/sbtx_patt_recev_mid_active_and_alarm32_seq.svh"
  `include "sequences/sbtx_patt_recev_on_patt_alarm_boundary_seq.svh"
  `include "sequences/sbtx_patt_recev_coincident_alarm_1ms_seq.svh"
  `include "sequences/sbtx_fifo_1phase_2phase_ser_done_seq.svh"
  `include "sequences/sbtx_fifo_2phase_empty_bubble_seq.svh"
  `include "sequences/sbtx_idle_priority_send_patt_vs_fifo_seq.svh"
  `include "sequences/sbtx_send_pattern_ignored_non_sbinit_seq.svh"
  `include "sequences/sbtx_send_pattern_drop_mid_serialize_seq.svh"
  `include "sequences/sbtx_mid_flight_opcode_and_abort_policy_seq.svh"
  `include "sequences/sbtx_full_constrained_random_stress_seq.svh"

  // UVM Components (bottom-up)
  `include "components/fsm_sbtx_driver.svh"
  `include "components/fsm_sbtx_monitor.svh"
  `include "components/fsm_sbtx_agent.svh"

  `include "components/fsm_sbtx_scoreboard.svh"
  `include "components/fsm_sbtx_subscriber.svh"
  `include "components/fsm_sbtx_environment.svh"

  // Tests (Base Test + VPlan T01..T17)
  `include "components/tests/fsm_sbtx_base_test.svh"
  `include "components/tests/sbtx_sanity_bringup_test.svh"
  `include "components/tests/sbtx_async_rst_all_states_test.svh"
  `include "components/tests/sbtx_patt_shortcut_reset_skew_test.svh"
  `include "components/tests/sbtx_patt_recev_in_pattern_off_test.svh"
  `include "components/tests/sbtx_timeout_8ms_fifo_lockout_test.svh"
  `include "components/tests/sbtx_soft_reentry_reset_sbinit_test.svh"
  `include "components/tests/sbtx_patt_alarm_guard_band_test.svh"
  `include "components/tests/sbtx_patt_recev_mid_active_and_alarm32_test.svh"
  `include "components/tests/sbtx_patt_recev_on_patt_alarm_boundary_test.svh"
  `include "components/tests/sbtx_patt_recev_coincident_alarm_1ms_test.svh"
  `include "components/tests/sbtx_fifo_1phase_2phase_ser_done_test.svh"
  `include "components/tests/sbtx_fifo_2phase_empty_bubble_test.svh"
  `include "components/tests/sbtx_idle_priority_send_patt_vs_fifo_test.svh"
  `include "components/tests/sbtx_send_pattern_ignored_non_sbinit_test.svh"
  `include "components/tests/sbtx_send_pattern_drop_mid_serialize_test.svh"
  `include "components/tests/sbtx_mid_flight_opcode_and_abort_policy_test.svh"
  `include "components/tests/sbtx_full_constrained_random_stress_test.svh"
endpackage
