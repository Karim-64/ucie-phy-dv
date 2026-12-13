`timescale 1ns/1ps

package async_fifo_mbtx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter int DATA_WIDTH = 64;   // FIFO word width in bytes
  parameter int FIFO_DEPTH = 4;    // FIFO depth (power of two)

  // Packed word type: DATA_WIDTH bytes = DATA_WIDTH*8 bits
  typedef logic [DATA_WIDTH-1:0][7:0] async_fifo_mbtx_word_t;

  // Configuration objects
  `include "cfg_obj/async_fifo_mbtx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/async_fifo_mbtx_agt_cfg_obj.svh"
  `include "cfg_obj/async_fifo_mbtx_env_cfg_obj.svh"

  // Transaction
  `include "sequences/async_fifo_mbtx_sequence_item.svh"

  // Sequencers
  `include "components/async_fifo_mbtx_write_sequencer.svh"
  `include "components/async_fifo_mbtx_read_sequencer.svh"
  `include "components/async_fifo_mbtx_virtual_sequencer.svh"

  // Sequences
  `include "sequences/async_fifo_mbtx_write_sequence.svh"
  `include "sequences/async_fifo_mbtx_read_sequence.svh"
  `include "sequences/async_fifo_mbtx_base_sequence.svh"

  // Drivers
  `include "components/async_fifo_mbtx_write_driver.svh"
  `include "components/async_fifo_mbtx_read_driver.svh"

  // Monitors
  `include "components/async_fifo_mbtx_write_monitor.svh"
  `include "components/async_fifo_mbtx_read_monitor.svh"

  // Agents
  `include "components/async_fifo_mbtx_write_agent.svh"
  `include "components/async_fifo_mbtx_read_agent.svh"

  // Environment components
  `include "components/async_fifo_mbtx_scoreboard.svh"
  `include "components/async_fifo_mbtx_subscriber.svh"
  `include "components/async_fifo_mbtx_environment.svh"
  `include "components/async_fifo_mbtx_base_test.svh"
endpackage
