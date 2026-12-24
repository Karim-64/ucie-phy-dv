`ifndef MBRX_TOP_VSEQR_SVH
`define MBRX_TOP_VSEQR_SVH

// Virtual Sequencer exposing all 3 active (driving) and 4 reactive (LCLK monitor-fed) sequencers.
class mbrx_top_vseqr extends uvm_sequencer;
  `uvm_component_utils(mbrx_top_vseqr)

  // ---- 3 Active (Driving) Sequencers ----
  Enable_Generator_MBRX_sequencer         en_gen_seqr;      // MBCLK: RST_n, Opcode_Sync, RVLD_P, Test_Resp
  per_lane_mbrx_sequencer                 per_lane_seqr;    // MBCLK: RD_P[15:0], width_degrade2, Width_Upd
  mbrx_top_err_thresh_sequencer           err_thresh_seqr;  // LCLK : Error_Threshold[15:0]

  // ---- 4 Reactive (Monitor + Sequencer, No Driver, LCLK) Sequencers ----
  Demapper_MBRX_LCLK_sequencer            demapper_seqr;    // LCLK : pl_data, pl_valid, pl_error, mb_rx_done
  mbrx_top_toggle_sync_reactive_sequencer vfe_sync_seqr;    // LCLK : valid_frame_error
  mbrx_top_toggle_sync_reactive_sequencer detec_sync_seqr;  // LCLK : detec_succ
  data_sync_ra_mbrx_sequencer             data_sync_ra_seqr;// LCLK : Comparison_Done

  function new(string name = "mbrx_top_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

`endif // MBRX_TOP_VSEQR_SVH
