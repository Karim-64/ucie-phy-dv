`ifndef DECODER_SBTX_BACK_TO_BACK_STREAMING_VSEQ_SVH
`define DECODER_SBTX_BACK_TO_BACK_STREAMING_VSEQ_SVH

class Decoder_SBTX_back_to_back_streaming_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_back_to_back_streaming_vseq)

  Decoder_SBTX_control_active_seq      control_active_seq;
  Decoder_SBTX_control_non_active_seq  control_non_active_seq;
  Decoder_SBTX_fifo_burst_stream_seq   fifo_active_burst_seq;
  Decoder_SBTX_fifo_burst_stream_seq   fifo_non_active_burst_seq;
  Decoder_SBTX_uirb_reactive_seq       uirb_seq;
  Decoder_SBTX_pe_random_bp_seq        pe_seq;

  function new(string name = "Decoder_SBTX_back_to_back_streaming_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    control_active_seq     = Decoder_SBTX_control_active_seq::type_id::create("control_active_seq");
    control_non_active_seq = Decoder_SBTX_control_non_active_seq::type_id::create("control_non_active_seq");
    fifo_active_burst_seq  = Decoder_SBTX_fifo_burst_stream_seq::type_id::create("fifo_active_burst_seq");
    fifo_non_active_burst_seq = Decoder_SBTX_fifo_burst_stream_seq::type_id::create("fifo_non_active_burst_seq");
    uirb_seq               = Decoder_SBTX_uirb_reactive_seq::type_id::create("uirb_seq");
    pe_seq                 = Decoder_SBTX_pe_random_bp_seq::type_id::create("pe_seq");

    fifo_active_burst_seq.num_pkts     = 32;
    fifo_non_active_burst_seq.num_pkts = 16;
    uirb_seq.min_delay = 1;
    uirb_seq.max_delay = 4;

    `uvm_info("DECODER_SBTX_VSEQ", "Starting zero-bubble back-to-back streaming scenario", UVM_LOW)

    // Burst 1: ACTIVE zero-bubble streaming (32+ packets)
    fork
      if (p_sequencer.control_seqr != null) control_active_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_active_burst_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr      != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
    if (p_sequencer.uirb_seqr    != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr      != null) p_sequencer.pe_seqr.stop_sequences();

    // Burst 2: non-ACTIVE zero-bubble streaming (16+ packets)
    control_non_active_seq.randomize_pstop = 1'b0;
    control_non_active_seq.fixed_pstop = 1'b0;

    fork
      if (p_sequencer.control_seqr != null) control_non_active_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_non_active_burst_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr      != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
    if (p_sequencer.uirb_seqr    != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr      != null) p_sequencer.pe_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_BACK_TO_BACK_STREAMING_VSEQ_SVH
