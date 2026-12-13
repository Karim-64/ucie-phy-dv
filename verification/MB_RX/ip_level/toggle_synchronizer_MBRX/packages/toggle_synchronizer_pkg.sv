// `timescale 1ns/1ps
package toggle_synchronizer_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/toggle_synchronizer_slow_drv_mon_cfg_obj.svh"
  `include "cfg_obj/toggle_synchronizer_slow_agt_cfg_obj.svh"
  `include "cfg_obj/toggle_synchronizer_fast_drv_mon_cfg_obj.svh"
  `include "cfg_obj/toggle_synchronizer_fast_agt_cfg_obj.svh"
  `include "cfg_obj/toggle_synchronizer_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/toggle_synchronizer_slow_sequence_item.svh"
  `include "sequences/toggle_synchronizer_fast_sequence_item.svh"

  // Agent sequencers (needed before sequences for p_sequencer)
  `include "components/toggle_synchronizer_slow_sequencer.svh"
  `include "components/toggle_synchronizer_fast_sequencer.svh"

  // Sequences
  `include "sequences/toggle_synchronizer_slow_base_sequence.svh"
  `include "sequences/toggle_synchronizer_slow_rst_sequence.svh"
  `include "sequences/toggle_synchronizer_fast_base_sequence.svh"
  `include "sequences/toggle_synchronizer_fast_rst_sequence.svh"

  // Agent components
  `include "components/toggle_synchronizer_slow_driver.svh"
  `include "components/toggle_synchronizer_slow_monitor.svh"
  `include "components/toggle_synchronizer_slow_agent.svh"
  `include "components/toggle_synchronizer_fast_driver.svh"
  `include "components/toggle_synchronizer_fast_monitor.svh"
  `include "components/toggle_synchronizer_fast_agent.svh"

  // Virtual sequencer / sequence
  `include "components/toggle_synchronizer_virtual_sequencer.svh"
  `include "sequences/toggle_synchronizer_virtual_sequence.svh"

  // Env-level components
  `include "components/toggle_synchronizer_scoreboard.svh"
  `include "components/toggle_synchronizer_subscriber.svh"
  `include "components/toggle_synchronizer_environment.svh"

  // Base Test
  `include "components/toggle_synchronizer_base_test.svh"
endpackage
