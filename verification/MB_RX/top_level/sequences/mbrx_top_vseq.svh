`ifndef MBRX_TOP_VSEQ_SVH
`define MBRX_TOP_VSEQ_SVH

// Top-level virtual sequence skeleton coordinating MB_RX active & reactive sequencers.
//
// Same-Cycle Reactive UVM Rules Applied:
//   1. All active base sequences (mbrx_top_en_gen_base_seq, mbrx_top_per_lane_base_seq,
//      mbrx_top_err_thresh_base_seq) publish seqr_aport.write(req) BEFORE finish_item(req)
//      to pair with bottom @(drv_cb) drivers.
//   2. Reactive helpers call seqr_fifo.flush(); seqr_fifo.get(rsp); directly after
//      finish_item() with NO dummy drive_idle(1) cycle beforehand (Guardrail #4).
//   3. Single-domain vs CDC (Guardrail #7): same-cycle Re-NBA handoff applies strictly
//      within one clock domain (e.g. LCLK reactive monitors -> LCLK err_thresh_seqr);
//      reactions crossing LCLK -> MBCLK naturally land on the next MBCLK edge.
//   4. Always trail active sequences with drive_idle() so active pins do not stay HIGH
//      during drain (Guardrail #6).
class mbrx_top_vseq extends uvm_sequence;
  `uvm_object_utils(mbrx_top_vseq)
  `uvm_declare_p_sequencer(mbrx_top_vseqr)

  function new(string name = "mbrx_top_vseq");
    super.new(name);
  endfunction

  // Reactive sampling helpers (flush stale cycles & grab current edge's Post-NBA sample)
  virtual task sample_demapper_lclk(output Demapper_MBRX_LCLK_sequence_item rsp);
    p_sequencer.demapper_seqr.seqr_fifo.flush();
    p_sequencer.demapper_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_vfe_sync(output toggle_synchronizer_slow_sequence_item rsp);
    p_sequencer.vfe_sync_seqr.seqr_fifo.flush();
    p_sequencer.vfe_sync_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_detec_sync(output toggle_synchronizer_slow_sequence_item rsp);
    p_sequencer.detec_sync_seqr.seqr_fifo.flush();
    p_sequencer.detec_sync_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_comp_done_sync(output data_sync_ra_mbrx_sequence_item rsp);
    p_sequencer.data_sync_ra_seqr.seqr_fifo.flush();
    p_sequencer.data_sync_ra_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task body();
    // TODO: Orchestrate Bring-Up & ACTIVE sequences across:
    //   - p_sequencer.en_gen_seqr     (mbrx_top_en_gen_base_seq)
    //   - p_sequencer.per_lane_seqr   (mbrx_top_per_lane_base_seq)
    //   - p_sequencer.err_thresh_seqr (mbrx_top_err_thresh_base_seq)
    // React to LCLK outputs via sample_* helpers above (flush -> get, no dummy idle cycle),
    // and end active streams with drive_idle().
    `uvm_info(get_type_name(), "mbrx_top_vseq skeleton body() invoked (TODO)", UVM_MEDIUM)
  endtask
endclass

`endif // MBRX_TOP_VSEQ_SVH
