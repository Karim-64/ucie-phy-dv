`timescale 1ns/1ps
package data_sync_ra_mbrx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter WIDTH = 16;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/data_sync_ra_mbrx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/data_sync_ra_mbrx_agt_cfg_obj.svh"
  `include "cfg_obj/data_sync_ra_mbrx_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/data_sync_ra_mbrx_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/data_sync_ra_mbrx_sequencer.svh"
  `include "components/data_sync_ra_mbrx_parent_sequencer.svh"

  // Sequences
  `include "sequences/data_sync_ra_mbrx_slow_rst_seq.svh"
  `include "sequences/data_sync_ra_mbrx_fast_rst_seq.svh"
  `include "sequences/data_sync_ra_mbrx_fast_idle_wait_seq.svh"
  `include "sequences/data_sync_ra_mbrx_fast_req_pulse_seq.svh"
  `include "sequences/data_sync_ra_mbrx_fast_req_hold_seq.svh"
  `include "sequences/data_sync_ra_mbrx_reactive_vseq.svh"

  // UVM Components (bottom-up)
  `include "components/data_sync_ra_mbrx_fast_driver.svh"
  `include "components/data_sync_ra_mbrx_slow_driver.svh"
  `include "components/data_sync_ra_mbrx_fast_monitor.svh"
  `include "components/data_sync_ra_mbrx_slow_monitor.svh"
  `include "components/data_sync_ra_mbrx_fast_agent.svh"
  `include "components/data_sync_ra_mbrx_slow_agent.svh"

  `include "components/data_sync_ra_mbrx_scoreboard.svh"
  `include "components/data_sync_ra_mbrx_subscriber.svh"
  `include "components/data_sync_ra_mbrx_environment.svh"

  // Base Test
  `include "components/data_sync_ra_mbrx_base_test.svh"
endpackage
