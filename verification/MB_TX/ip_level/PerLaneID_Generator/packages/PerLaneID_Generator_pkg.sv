`timescale 1ns/1ps
package PerLaneID_Generator_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/PerLaneID_Generator_drv_mon_cfg_obj.svh"
  `include "cfg_obj/PerLaneID_Generator_agt_cfg_obj.svh"
  `include "cfg_obj/PerLaneID_Generator_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/PerLaneID_Generator_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/PerLaneID_Generator_sequencer.svh"

  // Sequences
  `include "sequences/PerLaneID_Generator_base_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/PerLaneID_Generator_driver.svh"
  `include "components/PerLaneID_Generator_monitor.svh"
  `include "components/PerLaneID_Generator_agent.svh"

  `include "components/PerLaneID_Generator_scoreboard.svh"
  `include "components/PerLaneID_Generator_subscriber.svh"
  `include "components/PerLaneID_Generator_environment.svh"

  // Base Test
  `include "components/PerLaneID_Generator_base_test.svh"
endpackage
