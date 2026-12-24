`ifndef MBRX_TOP_OUT_TLM_ASSEMBLER_SVH
`define MBRX_TOP_OUT_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_tout_dm_mon)  // demapper (pl_data, pl_valid, pl_error, mb_rx_done)
`uvm_analysis_imp_decl(_tout_vfe_mon) // toggle_synchronizer_U0 (valid_frame_error)
`uvm_analysis_imp_decl(_tout_det_mon) // toggle_synchronizer_U1 (detec_succ)
`uvm_analysis_imp_decl(_tout_ra_mon)  // Data_Sync_RA_U0 (Comparison_Done)
`uvm_analysis_imp_decl(_tout_et_mon)  // err_thresh_faulty_agent (faulty_lanes)

// Event-Driven Full-Snapshot Top-Level OUTPUT Assembler:
//   - Deadlock-free & monitor-order-safe across all 5 LCLK monitors via a single
//     coalesced NBA event (->> lclk_ev) per LCLK edge.
//   - Whenever ANY output flag is 1'b1 on an LCLK edge (pl_valid, pl_error,
//     mb_rx_done, valid_frame_error, detec_succ, or Comparison_Done), emits ONE
//     mbrx_top_out_seq_item containing ALL actual LCLK outputs so mbrx_top_scoreboard
//     catches any flag spuriously asserted in an unrelated state.
class mbrx_top_out_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_top_out_tlm_assembler)

  // TLM Analysis Imps (from all 5 LCLK output monitors)
  uvm_analysis_imp_tout_dm_mon  #(Demapper_MBRX_LCLK_sequence_item,       mbrx_top_out_tlm_assembler) dm_mon_imp;
  uvm_analysis_imp_tout_vfe_mon #(toggle_synchronizer_slow_sequence_item, mbrx_top_out_tlm_assembler) vfe_mon_imp;
  uvm_analysis_imp_tout_det_mon #(toggle_synchronizer_slow_sequence_item, mbrx_top_out_tlm_assembler) det_mon_imp;
  uvm_analysis_imp_tout_ra_mon  #(data_sync_ra_mbrx_sequence_item,        mbrx_top_out_tlm_assembler) ra_mon_imp;
  uvm_analysis_imp_tout_et_mon  #(mbrx_top_err_thresh_seq_item,           mbrx_top_out_tlm_assembler) et_mon_imp;

  // Broadcast port to mbrx_top_scoreboard & mbrx_top_coverage
  uvm_analysis_port #(mbrx_top_out_seq_item) top_out_aport;

  // ---- Latest Cached LCLK Monitor Outputs ----
  logic [63:0][7:0]     lclk_pl_data      = '0;
  logic                 lclk_pl_valid     = 1'b0;
  logic                 lclk_pl_error     = 1'b0;
  logic                 lclk_mb_rx_done   = 1'b0;
  logic                 lclk_vfe          = 1'b0;
  logic                 lclk_detec_succ   = 1'b0;
  logic                 lclk_comp_done    = 1'b0;
  logic [NUM_LANES-1:0] lclk_faulty_lanes = '0;

  // ---- Coalesced NBA Event Barrier (eliminates LCLK monitor ordering races) ----
  event lclk_ev;
  bit   lclk_ev_pending = 1'b0;

  function new(string name = "mbrx_top_out_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    dm_mon_imp    = new("dm_mon_imp",    this);
    vfe_mon_imp   = new("vfe_mon_imp",   this);
    det_mon_imp   = new("det_mon_imp",   this);
    ra_mon_imp    = new("ra_mon_imp",    this);
    et_mon_imp    = new("et_mon_imp",    this);
    top_out_aport = new("top_out_aport", this);
  endfunction

  // ===========================================================================
  // Non-Blocking Analysis Write Callbacks
  // ===========================================================================
  protected function void schedule_lclk_step();
    if (!lclk_ev_pending) begin
      lclk_ev_pending = 1'b1;
      ->> lclk_ev;
    end
  endfunction

  virtual function void write_tout_dm_mon(Demapper_MBRX_LCLK_sequence_item t);
    if (t == null) return;
    lclk_pl_data    = t.pl_data;
    lclk_pl_valid   = t.pl_valid;
    lclk_pl_error   = t.pl_error;
    lclk_mb_rx_done = t.mb_rx_done;
    schedule_lclk_step();
  endfunction

  virtual function void write_tout_vfe_mon(toggle_synchronizer_slow_sequence_item t);
    if (t == null) return;
    lclk_vfe = t.event_out;
    schedule_lclk_step();
  endfunction

  virtual function void write_tout_det_mon(toggle_synchronizer_slow_sequence_item t);
    if (t == null) return;
    lclk_detec_succ = t.event_out;
    schedule_lclk_step();
  endfunction

  virtual function void write_tout_ra_mon(data_sync_ra_mbrx_sequence_item t);
    if (t == null) return;
    lclk_comp_done = t.Req_Syn;
    schedule_lclk_step();
  endfunction

  virtual function void write_tout_et_mon(mbrx_top_err_thresh_seq_item t);
    if (t == null) return;
    lclk_faulty_lanes = t.faulty_lanes;
    schedule_lclk_step();
  endfunction

  // ===========================================================================
  // Single Coalesced LCLK Evaluation Step (Full-Output Snapshot on Any Flag)
  // ===========================================================================
  protected function void step_lclk_cycle();
    if ((lclk_pl_valid   === 1'b1) || (lclk_pl_error   === 1'b1) ||
        (lclk_mb_rx_done === 1'b1) || (lclk_vfe        === 1'b1) ||
        (lclk_detec_succ === 1'b1) || (lclk_comp_done  === 1'b1)) begin
      mbrx_top_out_seq_item out_item = mbrx_top_out_seq_item::type_id::create("top_out_item");

      out_item.pl_data           = lclk_pl_data;
      out_item.pl_valid          = lclk_pl_valid;
      out_item.pl_error          = lclk_pl_error;
      out_item.mb_rx_done        = lclk_mb_rx_done;
      out_item.valid_frame_error = lclk_vfe;
      out_item.detec_succ        = lclk_detec_succ;
      out_item.Comparison_Done   = lclk_comp_done;
      out_item.faulty_lanes      = lclk_faulty_lanes;

      top_out_aport.write(out_item);
    end
  endfunction

  // ===========================================================================
  // Run Phase: Wakes Once Per LCLK Edge via Coalesced NBA Event
  // ===========================================================================
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(lclk_ev);
      lclk_ev_pending = 1'b0;
      step_lclk_cycle();
    end
  endtask
endclass

`endif // MBRX_TOP_OUT_TLM_ASSEMBLER_SVH
