`timescale 1ns/1ps
package FIFO_SBTX_pkg;
  import uvm_pkg::*;
  import packets_pkg::*;
  import Universal_pkg::SRC_ID;
  import Universal_pkg::DST_ID;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter FIFO_WIDTH = 64;
  parameter FIFO_DEPTH = 64;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/FIFO_SBTX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/FIFO_SBTX_agt_cfg_obj.svh"
  `include "cfg_obj/FIFO_SBTX_env_cfg_obj.svh"

  `include "cfg_obj/SBTX_fifo_status.svh"
  SBTX_fifo_status fifo_status = new("fifo_status");

  // Sequence Items
  `include "sequences/FIFO_SBTX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/FIFO_SBTX_sequencer.svh"

  // Sequences
  `include "sequences/FIFO_SBTX_rst_sequence.svh"
  `include "sequences/FIFO_SBTX_sanity_sequence.svh"
  `include "sequences/FIFO_SBTX_priority_sequence.svh"
  `include "sequences/FIFO_SBTX_no_comp_sequence.svh"
  `include "sequences/FIFO_SBTX_header_data_atomicity_sequence.svh"
  `include "sequences/FIFO_SBTX_data_marker_sequence.svh"
  `include "sequences/FIFO_SBTX_mid_rst_sequence.svh"
  `include "sequences/FIFO_SBTX_sim_rd_wr_sequence.svh"
  `include "sequences/FIFO_SBTX_stress_sequence.svh"
  `include "sequences/FIFO_SBTX_underflow_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/FIFO_SBTX_driver.svh"
  `include "components/FIFO_SBTX_monitor.svh"
  `include "components/FIFO_SBTX_agent.svh"

  `include "components/FIFO_SBTX_scoreboard.svh"
  `include "components/FIFO_SBTX_subscriber.svh"
  `include "components/FIFO_SBTX_environment.svh"

  // Tests
  `include "components/tests/FIFO_SBTX_rst_test.svh"
  `include "components/tests/FIFO_SBTX_sanity_test.svh"
  `include "components/tests/FIFO_SBTX_priority_test.svh"
  `include "components/tests/FIFO_SBTX_no_comp_test.svh"
  `include "components/tests/FIFO_SBTX_header_data_atomicity_test.svh"
  `include "components/tests/FIFO_SBTX_data_marker_test.svh"
  `include "components/tests/FIFO_SBTX_mid_rst_test.svh"
  `include "components/tests/FIFO_SBTX_sim_rd_wr_test.svh"
  `include "components/tests/FIFO_SBTX_stress_test.svh"
  `include "components/tests/FIFO_SBTX_underflow_test.svh"

endpackage
