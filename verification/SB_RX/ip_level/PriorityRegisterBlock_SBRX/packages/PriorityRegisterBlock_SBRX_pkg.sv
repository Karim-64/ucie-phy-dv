`timescale 1ns/1ps
package PriorityRegisterBlock_SBRX_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter DATA_WIDTH = 64;
  parameter CHUNK_WIDTH = 32;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/PriorityRegisterBlock_SBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/PriorityRegisterBlock_SBRX_agt_cfg_obj.svh"
  `include "cfg_obj/PriorityRegisterBlock_SBRX_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/PriorityRegisterBlock_SBRX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/PriorityRegisterBlock_SBRX_sequencer.svh"

  // Sequences
  `include "sequences/PriorityRegisterBlock_SBRX_base_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_reset_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_src_avail_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_arbitration_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_credit_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_clk_hs_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_data_integrity_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_protocol_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_ordering_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_stress_sequence.svh"
  `include "sequences/test_sequences/PriorityRegisterBlock_SBRX_error_inj_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/PriorityRegisterBlock_SBRX_driver.svh"
  `include "components/PriorityRegisterBlock_SBRX_monitor.svh"
  `include "components/PriorityRegisterBlock_SBRX_agent.svh"

  `include "components/PriorityRegisterBlock_SBRX_scoreboard.svh"
  `include "components/PriorityRegisterBlock_SBRX_subscriber.svh"
  `include "components/PriorityRegisterBlock_SBRX_environment.svh"

  // Tests
  `include "components/tests/PriorityRegisterBlock_SBRX_base_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_reset_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_src_avail_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_arbitration_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_credit_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_clk_hs_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_data_integrity_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_protocol_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_ordering_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_stress_test.svh"
  `include "components/tests/PriorityRegisterBlock_SBRX_error_inj_test.svh"
endpackage
