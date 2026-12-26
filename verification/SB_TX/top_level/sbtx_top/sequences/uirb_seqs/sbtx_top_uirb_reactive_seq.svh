`ifndef SBTX_TOP_UIRB_REACTIVE_SEQ_SVH
`define SBTX_TOP_UIRB_REACTIVE_SEQ_SVH

// =============================================================================
// Configurable Reactive UIRB Responder Sequence (runs on decoder_uirb_seqr)
// =============================================================================
// Started in the background (fork ... join_none) so any test with Local RARs
// automatically gets reactive UIRB_Done + UIRB_Resp handling with configurable
// delay bounds from sbtx_top_vseq_cfg.
// =============================================================================
class sbtx_top_uirb_reactive_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(sbtx_top_uirb_reactive_seq)

  sbtx_top_vseq_cfg cfg;

  function new(string name = "sbtx_top_uirb_reactive_seq");
    super.new(name);
  endfunction

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(sbtx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal("UIRB_REACT_SEQ", "sbtx_top_vseq_cfg not set (neither handle nor config_db)")
    end

    // Reset static register-space model & latency tracker at start of simulation
    Decoder_SBTX_uirb_sequence_item::reset_history();

    // Drive initial 2 idle cycles at t=0 without blocking on monitor
    drive_uirb_idle(.cycles(2), .wait_mon(1'b0));

    if (!cfg.uirb_enable)
      return;

    // Continuous reactive loop: answer every UIRB_RD_EN / UIRB_WR_EN observed on mon_cb
    forever begin
      p_sequencer.seqr_fifo.get(mon_item);

      req = Decoder_SBTX_uirb_sequence_item::type_id::create("uirb_req");
      start_item(req);

      // Sanitize 4-state X during initial power-on reset cycles
      if ($isunknown(mon_item.uirb_rd_en) || $isunknown(mon_item.uirb_wr_en)) begin
        req.uirb_be    = '0;
        req.uirb_wr_en = 1'b0;
        req.uirb_rd_en = 1'b0;
        req.uirb_addr  = '0;
        req.uirb_data  = '0;
      end
      else begin
        req.uirb_be    = mon_item.uirb_be;
        req.uirb_wr_en = mon_item.uirb_wr_en;
        req.uirb_rd_en = mon_item.uirb_rd_en;
        req.uirb_addr  = mon_item.uirb_addr;
        req.uirb_data  = mon_item.uirb_data;
      end

      if (!req.randomize() with {
        done_delay inside {[local::cfg.uirb_min_delay : local::cfg.uirb_max_delay]};
      }) begin
        `uvm_fatal("UIRB_REACT_SEQ", "Randomization failed in sbtx_top_uirb_reactive_seq")
      end

      p_sequencer.seqr_aport.write(req);
      finish_item(req);
    end
  endtask
endclass

`endif // SBTX_TOP_UIRB_REACTIVE_SEQ_SVH
