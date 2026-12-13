`timescale 1ns/1ps
package Timer_MBRX_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter NO_OF_CYCLES = 32;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/Timer_MBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Timer_MBRX_agt_cfg_obj.svh"
  `include "cfg_obj/Timer_MBRX_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/Timer_MBRX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/Timer_MBRX_sequencer.svh"

  // Sequences
  `include "sequences/Timer_MBRX_base_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/Timer_MBRX_driver.svh"
  `include "components/Timer_MBRX_monitor.svh"
  `include "components/Timer_MBRX_agent.svh"

  `include "components/Timer_MBRX_scoreboard.svh"
  `include "components/Timer_MBRX_subscriber.svh"
  `include "components/Timer_MBRX_environment.svh"

  // Base Test
  `include "components/Timer_MBRX_base_test.svh"
endpackage
