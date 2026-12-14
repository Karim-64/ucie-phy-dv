`timescale 1ns/1ps
package VALTRAIN_Generator_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/VALTRAIN_Generator_drv_mon_cfg_obj.svh"
  `include "cfg_obj/VALTRAIN_Generator_agt_cfg_obj.svh"
  `include "cfg_obj/VALTRAIN_Generator_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/VALTRAIN_Generator_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/VALTRAIN_Generator_sequencer.svh"

  // Sequences
  `include "sequences/VALTRAIN_Generator_base_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/VALTRAIN_Generator_driver.svh"
  `include "components/VALTRAIN_Generator_monitor.svh"
  `include "components/VALTRAIN_Generator_agent.svh"

  `include "components/VALTRAIN_Generator_scoreboard.svh"
  `include "components/VALTRAIN_Generator_subscriber.svh"
  `include "components/VALTRAIN_Generator_environment.svh"

  // Base Test
  `include "components/VALTRAIN_Generator_base_test.svh"
endpackage
