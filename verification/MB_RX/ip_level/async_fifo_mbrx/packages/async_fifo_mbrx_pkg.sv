`timescale 1ns/1ps

package async_fifo_mbrx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  //--------------------------------------------------------------------
  // Shared design parameters (only these values are supported by the
  // MB_RX specification: 128-bit words, 16 words, 64-byte chunks).
  //--------------------------------------------------------------------
  parameter int W_D_SIZE       = 128;   // write word width in bits (16 bytes)
  parameter int F_DEPTH        = 16;    // number of stored words
  parameter int R_D_SIZE_Bytes = 64;    // read chunk size in bytes (4 words)
  parameter int P_SIZE         = 5;     // pointer width (log2(F_DEPTH)+1)
  parameter int CHUNK_WORDS    = 4;     // words consumed per pop
  parameter int CHUNKS         = F_DEPTH / CHUNK_WORDS;

  // One write word (128 bits) and one read chunk (64 bytes).
  typedef logic [W_D_SIZE-1:0]             async_fifo_mbrx_word_t;
  typedef logic [R_D_SIZE_Bytes-1:0][7:0]  async_fifo_mbrx_chunk_t;

  // Configuration objects
  `include "cfg_obj/async_fifo_mbrx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/async_fifo_mbrx_agt_cfg_obj.svh"
  `include "cfg_obj/async_fifo_mbrx_env_cfg_obj.svh"

  // Transaction
  `include "sequences/async_fifo_mbrx_sequence_item.svh"

  // Sequencers
  `include "components/async_fifo_mbrx_write_sequencer.svh"
  `include "components/async_fifo_mbrx_read_sequencer.svh"
  `include "components/async_fifo_mbrx_virtual_sequencer.svh"

  // Sequences
  `include "sequences/async_fifo_mbrx_write_sequence.svh"
  `include "sequences/async_fifo_mbrx_read_sequence.svh"
  `include "sequences/async_fifo_mbrx_base_sequence.svh"

  // Drivers
  `include "components/async_fifo_mbrx_write_driver.svh"
  `include "components/async_fifo_mbrx_read_driver.svh"

  // Monitors
  `include "components/async_fifo_mbrx_write_monitor.svh"
  `include "components/async_fifo_mbrx_read_monitor.svh"

  // Agents
  `include "components/async_fifo_mbrx_write_agent.svh"
  `include "components/async_fifo_mbrx_read_agent.svh"

  // Environment components
  `include "components/async_fifo_mbrx_scoreboard.svh"
  `include "components/async_fifo_mbrx_subscriber.svh"
  `include "components/async_fifo_mbrx_environment.svh"
  `include "components/async_fifo_mbrx_base_test.svh"
endpackage
