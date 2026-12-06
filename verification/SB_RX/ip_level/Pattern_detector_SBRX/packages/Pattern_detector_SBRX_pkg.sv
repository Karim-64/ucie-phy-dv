`timescale 1ns/1ps
package Pattern_detector_SBRX_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  parameter DATA_WIDTH = 64;

  // Configuration Objects (bottom-up: drv/mon -> agt -> env)
  `include "cfg_obj/Pattern_detector_SBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Pattern_detector_SBRX_agt_cfg_obj.svh"
  `include "cfg_obj/Pattern_detector_SBRX_env_cfg_obj.svh"

  // Sequence Items
  `include "sequences/Pattern_detector_SBRX_sequence_item.svh"

  // UVM Sequencer to be able to uvm_declare_p_sequencer
  `include "components/Pattern_detector_SBRX_sequencer.svh"

  // Sequences (base first, then per-category sequences)
  `include "sequences/Pattern_detector_SBRX_base_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat1_reset_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat2_pattern_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat3_sbinit_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat4_valid_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat5_sequencing_sequence.svh"
  `include "sequences/Pattern_detector_SBRX_cat6_corner_sequence.svh"

  // UVM Components (bottom-up)
  `include "components/Pattern_detector_SBRX_driver.svh"
  `include "components/Pattern_detector_SBRX_monitor.svh"
  `include "components/Pattern_detector_SBRX_agent.svh"

  `include "components/Pattern_detector_SBRX_scoreboard.svh"
  `include "components/Pattern_detector_SBRX_subscriber.svh"
  `include "components/Pattern_detector_SBRX_environment.svh"

  // Tests (base test running all categories, plus per-category tests)
  `include "components/Pattern_detector_SBRX_base_test.svh"
  `include "components/Pattern_detector_SBRX_cat1_reset_test.svh"
  `include "components/Pattern_detector_SBRX_cat2_pattern_test.svh"
  `include "components/Pattern_detector_SBRX_cat3_sbinit_test.svh"
  `include "components/Pattern_detector_SBRX_cat4_valid_test.svh"
  `include "components/Pattern_detector_SBRX_cat5_sequencing_test.svh"
  `include "components/Pattern_detector_SBRX_cat6_corner_test.svh"
endpackage
