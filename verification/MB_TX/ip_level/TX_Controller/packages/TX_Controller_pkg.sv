`timescale 1ns/1ps
package TX_Controller_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/TX_Controller_drv_mon_cfg_obj.svh"
  `include "cfg_obj/TX_Controller_agt_cfg_obj.svh"
  `include "cfg_obj/TX_Controller_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/TX_Controller_driver_seq_item.svh"
  `include "sequences/TX_Controller_mon_seq_item.svh"

  // The directed sequences count event wait budgets in sampled MB_CLK cycles.
  function automatic void check_wait_budget(
    string event_name,
    int unsigned elapsed,
    int unsigned limit,
    TX_Controller_mon_sequence_item sample
  );
    if (elapsed >= limit)
      `uvm_fatal("TXC_TIMEOUT", $sformatf("%s missing after %0d MB_CLK cycles. Last sample: %s",
        event_name, elapsed, sample.convert2string()))
  endfunction

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/TX_Controller_sequencer.svh"

  // Sequences
  `include "sequences/TXC_01_sequences.svh"
  `include "sequences/TXC_02_sequences.svh"
  `include "sequences/TXC_03_sequences.svh"

  // UVM Components (bottom-up)
  `include "components/TX_Controller_driver.svh"
  `include "components/TX_Controller_monitor.svh"
  `include "components/TX_Controller_agent.svh"

  `include "components/TX_Controller_scoreboard.svh"
  `include "components/TX_Controller_subscriber.svh"
  `include "components/TX_Controller_environment.svh"

  // Base Test
  `include "components/TX_Controller_base_test.svh"
endpackage
