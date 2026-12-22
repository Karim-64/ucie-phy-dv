`ifndef DECODER_SBTX_PROGRESS_STOP_VSEQ_SVH
`define DECODER_SBTX_PROGRESS_STOP_VSEQ_SVH

class Decoder_SBTX_progress_stop_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_progress_stop_vseq)

  Decoder_SBTX_control_progress_stop_seq ctrl_seq;
  Decoder_SBTX_fifo_mixed_stream_seq     fifo_seq;
  Decoder_SBTX_uirb_reactive_seq         uirb_seq;
  Decoder_SBTX_pe_random_bp_seq          pe_seq;

  function new(string name = "Decoder_SBTX_progress_stop_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    ctrl_seq         = Decoder_SBTX_control_progress_stop_seq::type_id::create("ctrl_seq");
    fifo_seq         = Decoder_SBTX_fifo_mixed_stream_seq::type_id::create("fifo_seq");
    uirb_seq         = Decoder_SBTX_uirb_reactive_seq::type_id::create("uirb_seq");
    pe_seq           = Decoder_SBTX_pe_random_bp_seq::type_id::create("pe_seq");
    uirb_seq.min_delay = 1;
    uirb_seq.max_delay = 2;

    `uvm_info("DECODER_SBTX_VSEQ", "Starting Progress_Stop scenario", UVM_LOW)

    fork
      if (p_sequencer.control_seqr != null) ctrl_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr   != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.uirb_seqr != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr   != null) p_sequencer.pe_seqr.stop_sequences();
    if (p_sequencer.fifo_seqr   != null) p_sequencer.fifo_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_PROGRESS_STOP_VSEQ_SVH
