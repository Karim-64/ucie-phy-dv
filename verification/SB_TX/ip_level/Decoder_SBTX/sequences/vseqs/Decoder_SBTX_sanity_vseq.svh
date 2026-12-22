`ifndef DECODER_SBTX_SANITY_VSEQ_SVH
`define DECODER_SBTX_SANITY_VSEQ_SVH

class Decoder_SBTX_sanity_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_sanity_vseq)

  Decoder_SBTX_control_active_seq control_seq;
  Decoder_SBTX_fifo_sanity_seq    fifo_seq;
  Decoder_SBTX_uirb_reactive_seq  uirb_seq;
  Decoder_SBTX_pe_grant_seq       pe_seq;

  function new(string name = "Decoder_SBTX_sanity_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();

    control_seq = Decoder_SBTX_control_active_seq::type_id::create("control_seq");
    fifo_seq    = Decoder_SBTX_fifo_sanity_seq::type_id::create("fifo_seq");
    uirb_seq    = Decoder_SBTX_uirb_reactive_seq::type_id::create("uirb_seq");
    pe_seq      = Decoder_SBTX_pe_grant_seq::type_id::create("pe_seq");

    uirb_seq.min_delay            = 1;
    uirb_seq.max_delay            = 1;

    `uvm_info("DECODER_SBTX_sanity_VSEQ", "Starting sanity sequences", UVM_LOW)
    fork
      if (p_sequencer.control_seqr != null) control_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr      != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
    if (p_sequencer.uirb_seqr    != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr      != null) p_sequencer.pe_seqr.stop_sequences();

    `uvm_info("DECODER_SBTX_sanity_VSEQ", "All Verification Scenarios Completed.", UVM_LOW)
  endtask
endclass

`endif // DECODER_SBTX_SANITY_VSEQ_SVH
