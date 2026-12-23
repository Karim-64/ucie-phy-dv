
package Demapper_MBRX_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Shared design parameters
  import Universal_pkg::*;

  parameter R_D_SIZE_Bytes = 64;
  parameter NO_OF_CYCLES   = 3;
  parameter int CHUNK_WORDS    = 4;

  typedef logic [W_D_SIZE-1:0] async_fifo_mbrx_word_t;
  typedef logic [R_D_SIZE_Bytes-1:0][7:0] async_fifo_mbrx_chunk_t;


  // ---------------------------------------------------------------------------
  // Configuration Objects
  // ---------------------------------------------------------------------------

  `include "cfg_obj/Demapper_MBRX_MB_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Demapper_MBRX_LCLK_drv_mon_cfg_obj.svh"
  `include "cfg_obj/Demapper_MBRX_MB_agt_cfg_obj.svh"
  `include "cfg_obj/Demapper_MBRX_LCLK_agt_cfg_obj.svh"
  `include "cfg_obj/Demapper_MBRX_env_cfg_obj.svh"

  `include "cfg_obj/timer_cfg_obj/Timer_MBRX_drv_mon_cfg_obj.svh"
  `include "cfg_obj/timer_cfg_obj/Timer_MBRX_agt_cfg_obj.svh"
  `include "cfg_obj/timer_cfg_obj/Timer_MBRX_env_cfg_obj.svh"

  `include "cfg_obj/wr_control_cfg_obj/wr_control_drv_mon_cfg_obj.svh"
  `include "cfg_obj/wr_control_cfg_obj/wr_control_agt_cfg_obj.svh"
  `include "cfg_obj/wr_control_cfg_obj/wr_control_env_cfg_obj.svh"

  `include "cfg_obj/aync_fifo_cfg_obj/async_fifo_mbrx_drv_mon_cfg_obj.svh"
  `include "cfg_obj/aync_fifo_cfg_obj/async_fifo_mbrx_agt_cfg_obj.svh"
  `include "cfg_obj/aync_fifo_cfg_obj/async_fifo_mbrx_env_cfg_obj.svh"

  `include "cfg_obj/toggle_sync_cfg_obj/toggle_synchronizer_fast_drv_mon_cfg_obj.svh"
  `include "cfg_obj/toggle_sync_cfg_obj/toggle_synchronizer_slow_drv_mon_cfg_obj.svh"
  `include "cfg_obj/toggle_sync_cfg_obj/toggle_synchronizer_fast_agt_cfg_obj.svh"
  `include "cfg_obj/toggle_sync_cfg_obj/toggle_synchronizer_slow_agt_cfg_obj.svh"
  `include "cfg_obj/toggle_sync_cfg_obj/toggle_synchronizer_env_cfg_obj.svh"


  // ---------------------------------------------------------------------------
  // Sequence Items
  // ---------------------------------------------------------------------------

  `include "sequences/sequence_items/Demapper_MBRX_MB_sequence_item.svh"
  `include "sequences/sequence_items/Demapper_MBRX_LCLK_sequence_item.svh"
  `include "sequences/sequence_items/timer_sequence_items/Timer_MBRX_sequence_item.svh"
  `include "sequences/sequence_items/w_control_sequence_items/wr_control_sequence_item.svh"
  `include "sequences/sequence_items/async_fifo_sequence_item/async_fifo_mbrx_sequence_item.svh"
  `include "sequences/sequence_items/toggle_sync_sequence_items/toggle_synchronizer_fast_sequence_item.svh"
  `include "sequences/sequence_items/toggle_sync_sequence_items/toggle_synchronizer_slow_sequence_item.svh"


  // ---------------------------------------------------------------------------
  // Sequencers
  // ---------------------------------------------------------------------------

  `include "components/MB_agent/Demapper_MBRX_MB_sequencer.svh"
  `include "components/LCLK_agent/Demapper_MBRX_LCLK_sequencer.svh"
  `include "components/Demapper_MBRX_vseqr.svh"

  `include "components/async_fifo_components/async_fifo_mbrx_write_sequencer.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_read_sequencer.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_virtual_sequencer.svh"

  `include "components/wr_control_components/wr_control_sequencer.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_slow_sequencer.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_fast_sequencer.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_virtual_sequencer.svh"
  `include "components/timer_components/Timer_MBRX_sequencer.svh"


  // ---------------------------------------------------------------------------
  // Drivers & Monitors
  // ---------------------------------------------------------------------------

  `include "components/MB_agent/Demapper_MBRX_MB_driver.svh"
  `include "components/MB_agent/Demapper_MBRX_MB_monitor.svh"
  `include "components/LCLK_agent/Demapper_MBRX_LCLK_driver.svh"
  `include "components/LCLK_agent/Demapper_MBRX_LCLK_monitor.svh"

  `include "components/timer_components/Timer_MBRX_driver.svh"
  `include "components/timer_components/Timer_MBRX_monitor.svh"

  `include "components/wr_control_components/wr_control_monitor.svh"
  `include "components/wr_control_components/wr_control_driver.svh"

  `include "components/async_fifo_components/async_fifo_mbrx_write_driver.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_read_driver.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_write_monitor.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_read_monitor.svh"

  `include "components/toggle_sync_components/toggle_synchronizer_decls.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_slow_driver.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_fast_driver.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_fast_monitor.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_slow_monitor.svh"


  // ---------------------------------------------------------------------------
  // Agents
  // ---------------------------------------------------------------------------

  `include "components/MB_agent/Demapper_MBRX_MB_agent.svh"
  `include "components/LCLK_agent/Demapper_MBRX_LCLK_agent.svh"

  `include "components/timer_components/Timer_MBRX_agent.svh"
  `include "components/wr_control_components/wr_control_agent.svh"

  `include "components/async_fifo_components/async_fifo_mbrx_write_agent.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_read_agent.svh"

  `include "components/toggle_sync_components/toggle_synchronizer_fast_agent.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_slow_agent.svh"


  // ---------------------------------------------------------------------------
  // Sequences
  // ---------------------------------------------------------------------------

  `include "sequences/async_fifo_sequences/async_fifo_mbrx_write_sequence.svh"
  `include "sequences/async_fifo_sequences/async_fifo_mbrx_read_sequence.svh"
  `include "sequences/async_fifo_sequences/async_fifo_mbrx_base_sequence.svh"

  `include "sequences/timer_sequences/Timer_MBRX_base_sequence.svh"

  `include "sequences/toggle_sync_sequences/toggle_synchronizer_slow_base_sequence.svh"
  `include "sequences/toggle_sync_sequences/toggle_synchronizer_slow_rst_sequence.svh"
  `include "sequences/toggle_sync_sequences/toggle_synchronizer_fast_base_sequence.svh"
  `include "sequences/toggle_sync_sequences/toggle_synchronizer_fast_rst_sequence.svh"
  `include "sequences/toggle_sync_sequences/toggle_synchronizer_virtual_sequence.svh"

  `include "sequences/wr_control_sequences/wr_control_base_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_degraded_lower_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_degraded_upper_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_reset_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_full_width_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_negative_sequence.svh"
  `include "sequences/wr_control_sequences/wr_control_random_sequence.svh"

  `include "sequences/LCLK_seqs/Demapper_MBRX_LCLK_base_seq.svh"
  `include "sequences/LCLK_seqs/Demapper_MBRX_LCLK_rst_seq.svh"
  `include "sequences/LCLK_seqs/Demapper_MBRX_LCLK_hold_rst_seq.svh"

  `include "sequences/MB_seqs/Demapper_MBRX_MB_base_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_rst_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_width_update_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_active_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_one_random_chunk_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_rst_mid_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_end_of_traffic_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_exit_active_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_fifo_full_seq.svh"
  `include "sequences/MB_seqs/Demapper_MBRX_MB_non_active_seq.svh"

  `include "sequences/Demapper_MBRX_random_traffic_seq.svh"
  `include "sequences/Demapper_MBRX_vseq.svh"


  // ---------------------------------------------------------------------------
  // Scoreboards & Subscribers
  // ---------------------------------------------------------------------------

  `include "components/Demapper_MBRX_scoreboard.svh"
  `include "components/Demapper_MBRX_coverage.svh"

  // Timer
  `include "components/timer_components/Timer_MBRX_scoreboard.svh"
  `include "components/timer_components/Timer_MBRX_subscriber.svh"

  // WR Control
  `include "components/wr_control_components/wr_control_scoreboard.svh"
  `include "components/wr_control_components/wr_control_subscriber.svh"

  // Async FIFO
  `include "components/async_fifo_components/async_fifo_mbrx_scoreboard.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_subscriber.svh"

  // Toggle Synchronizer
  `include "components/toggle_sync_components/toggle_synchronizer_scoreboard.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_subscriber.svh"


  // ---------------------------------------------------------------------------
  // Child Environments
  // ---------------------------------------------------------------------------

  `include "components/timer_components/Timer_MBRX_environment.svh"
  `include "components/wr_control_components/wr_control_environment.svh"
  `include "components/async_fifo_components/async_fifo_mbrx_environment.svh"
  `include "components/toggle_sync_components/toggle_synchronizer_environment.svh"


  // ---------------------------------------------------------------------------
  // Main Environment - MUST BE AFTER CHILD ENVIRONMENTS
  // ---------------------------------------------------------------------------

  `include "components/Demapper_MBRX_environment.svh"


  // ---------------------------------------------------------------------------
  // Base Test
  // ---------------------------------------------------------------------------

  `include "components/Demapper_MBRX_base_test.svh"

endpackage : Demapper_MBRX_pkg
