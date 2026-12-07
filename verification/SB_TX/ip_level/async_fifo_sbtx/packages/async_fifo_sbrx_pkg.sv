`timescale 1ns/1ps
package async_fifo_sbrx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters (Async_fifo_SBTX)
  parameter DATA_WIDTH = 64;
  parameter F_DEPTH    = 64;
  parameter P_SIZE     = 7;

  // Configuration objects
`include "cfg_obj/async_fifo_sbrx_drv_mon_cfg_obj.svh"
`include "cfg_obj/async_fifo_sbrx_agt_cfg_obj.svh"
`include "cfg_obj/async_fifo_sbrx_env_cfg_obj.svh"

// Transaction
`include "sequences/async_fifo_sbrx_sequence_item.svh"

// Sequencers
`include "components/async_fifo_sbrx_write_sequencer.svh"
`include "components/async_fifo_sbrx_read_sequencer.svh"
`include "components/async_fifo_sbrx_virtual_sequencer.svh"

// Sequences
`include "sequences/async_fifo_sbrx_write_sequence.svh"
`include "sequences/async_fifo_sbrx_read_sequence.svh"
`include "sequences/async_fifo_sbrx_base_sequence.svh"
`include "sequences/async_fifo_sbrx_reset_sequence.svh"
`include "sequences/async_fifo_sbrx_write_iface_sequence.svh"
`include "sequences/async_fifo_sbrx_read_iface_sequence.svh"
`include "sequences/async_fifo_sbrx_flags_sequence.svh"
`include "sequences/async_fifo_sbrx_data_integrity_sequence.svh"
`include "sequences/async_fifo_sbrx_flow_control_sequence.svh"
`include "sequences/async_fifo_sbrx_wrap_around_sequence.svh"
`include "sequences/async_fifo_sbrx_ovf_udf_sequence.svh"
`include "sequences/async_fifo_sbrx_signoff_sequence.svh"
`include "sequences/async_fifo_sbrx_regression_sequence.svh"

// Drivers
`include "components/async_fifo_sbrx_write_driver.svh"
`include "components/async_fifo_sbrx_read_driver.svh"

// Monitors
`include "components/async_fifo_sbrx_write_monitor.svh"
`include "components/async_fifo_sbrx_read_monitor.svh"

// Agents
`include "components/async_fifo_sbrx_write_agent.svh"
`include "components/async_fifo_sbrx_read_agent.svh"

// Environment components
`include "components/async_fifo_sbrx_scoreboard.svh"
`include "components/async_fifo_sbrx_subscriber.svh"
`include "components/async_fifo_sbrx_environment.svh"

// Tests
`include "components/tests/async_fifo_sbrx_base_test.svh"
`include "components/tests/async_fifo_sbrx_reset_test.svh"
`include "components/tests/async_fifo_sbrx_write_iface_test.svh"
`include "components/tests/async_fifo_sbrx_read_iface_test.svh"
`include "components/tests/async_fifo_sbrx_flags_test.svh"
`include "components/tests/async_fifo_sbrx_data_integrity_test.svh"
`include "components/tests/async_fifo_sbrx_flow_control_test.svh"
`include "components/tests/async_fifo_sbrx_wrap_around_test.svh"
`include "components/tests/async_fifo_sbrx_ovf_udf_test.svh"
`include "components/tests/async_fifo_sbrx_signoff_test.svh"
`include "components/tests/async_fifo_sbrx_regression_test.svh"
endpackage
