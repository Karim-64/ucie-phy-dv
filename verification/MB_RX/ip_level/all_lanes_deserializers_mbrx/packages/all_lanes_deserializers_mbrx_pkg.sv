`timescale 1ns/1ps
package all_lanes_deserializers_mbrx_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter  FRAME_LENGTH = 8;
  parameter  NUM_LANES    = 16;
  localparam W_D_SIZE     = FRAME_LENGTH * NUM_LANES;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/all_lanes_deserializers_mbrx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/all_lanes_deserializers_mbrx_agt_cfg_obj.svh"
  `include "cfg_obj/all_lanes_deserializers_mbrx_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/all_lanes_deserializers_mbrx_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/all_lanes_deserializers_mbrx_sequencer.svh"

  // Sequences
  `include "sequences/all_lanes_deserializers_mbrx_base_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/all_lanes_deserializers_mbrx_driver.svh"
  `include "components/all_lanes_deserializers_mbrx_monitor.svh"
  `include "components/all_lanes_deserializers_mbrx_agent.svh"

  `include "components/all_lanes_deserializers_mbrx_scoreboard.svh"
  `include "components/all_lanes_deserializers_mbrx_subscriber.svh"
  `include "components/all_lanes_deserializers_mbrx_environment.svh"

  // Base Test
  `include "components/all_lanes_deserializers_mbrx_base_test.svh"
endpackage
