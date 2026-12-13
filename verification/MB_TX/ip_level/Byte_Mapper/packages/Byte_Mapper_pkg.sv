`timescale 1ns/1ps
package Byte_Mapper_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `define COLOR_RED     "\033[1;31m"
  `define COLOR_GREEN   "\033[1;32m"
  `define COLOR_YELLOW  "\033[1;33m"
  `define COLOR_BLUE    "\033[1;34m"
  `define COLOR_RESET   "\033[0m"

  // Shared design parameters

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/Byte_Mapper_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Byte_Mapper_agt_cfg_obj.svh"
  `include "cfg_obj/Byte_Mapper_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/Byte_Mapper_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/Byte_Mapper_sequencer.svh"

  // Test-specific sequences per V-plan
  `include "sequences/idle_and_start_test/Byte_Mapper_seq_idle_outputs.svh"
  `include "sequences/idle_and_start_test/Byte_Mapper_seq_power_up.svh"
  `include "sequences/disabled_lanes_test/Byte_Mapper_seq_width00_outputs.svh"
  `include "sequences/full_width_mapping_test/Byte_Mapper_seq_full_width_mapping.svh"
  `include "sequences/half_width_mapping_test/Byte_Mapper_seq_half_width_mapping.svh"
  `include "sequences/control_signals_test/Byte_Mapper_seq_chunk_control_signals.svh"
  `include "sequences/mid_chunk_change_test/Byte_Mapper_seq_data_change.svh"
  `include "sequences/mid_chunk_change_test/Byte_Mapper_seq_en_drop.svh"
  `include "sequences/mid_chunk_change_test/Byte_Mapper_seq_width_change_between_chunks.svh"
  `include "sequences/back_to_back_chunks_test/Byte_Mapper_seq_gap_and_slot_sweep.svh"
  `include "sequences/back_to_back_chunks_test/Byte_Mapper_seq_en_held.svh"
  `include "sequences/integrity_and_invariants_test/Byte_Mapper_seq_random_chunks.svh"
  `include "sequences/controller_integration_test/Byte_Mapper_seq_controller_handshake.svh"

  // UVM Components (bottom-up)
  `include "components/Byte_Mapper_driver.svh"
  `include "components/Byte_Mapper_monitor.svh"
  `include "components/Byte_Mapper_agent.svh"

  `include "components/Byte_Mapper_scoreboard.svh"
  `include "components/Byte_Mapper_subscriber.svh"
  `include "components/Byte_Mapper_environment.svh"

  // Base Test
  `include "components/Byte_Mapper_base_test.svh"

  // Tests per V-plan (all extend Byte_Mapper_base_test)
  `include "components/tests/idle_and_start_test/Byte_Mapper_test_idle_and_start_test.svh"
  `include "components/tests/disabled_lanes_test/Byte_Mapper_test_disabled_lanes_test.svh"
  `include "components/tests/full_width_mapping_test/Byte_Mapper_test_full_width_mapping_test.svh"
  `include "components/tests/half_width_mapping_test/Byte_Mapper_test_half_width_mapping_test.svh"
  `include "components/tests/control_signals_test/Byte_Mapper_test_control_signals_test.svh"
  `include "components/tests/mid_chunk_change_test/Byte_Mapper_test_mid_chunk_change_test.svh"
  `include "components/tests/back_to_back_chunks_test/Byte_Mapper_test_back_to_back_chunks_test.svh"
  `include "components/tests/integrity_and_invariants_test/Byte_Mapper_test_integrity_and_invariants_test.svh"
  `include "components/tests/controller_integration_test/Byte_Mapper_test_controller_integration_test.svh"
endpackage
