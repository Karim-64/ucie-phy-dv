`ifndef DECODER_SBTX_ACTIVE_D2D_FORWARD_VSEQ_SVH
`define DECODER_SBTX_ACTIVE_D2D_FORWARD_VSEQ_SVH

class Decoder_SBTX_active_d2d_forward_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_active_d2d_forward_vseq)

  Decoder_SBTX_control_active_seq  control_active_seq;
  Decoder_SBTX_fifo_active_d2d_seq fifo_seq;
  Decoder_SBTX_pe_grant_seq        pe_seq;
  Decoder_SBTX_uirb_idle_seq       uirb_seq;

  function new(string name = "Decoder_SBTX_active_d2d_forward_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    control_active_seq = Decoder_SBTX_control_active_seq::type_id::create("control_active_seq");
    fifo_seq           = Decoder_SBTX_fifo_active_d2d_seq::type_id::create("fifo_seq");
    pe_seq             = Decoder_SBTX_pe_grant_seq::type_id::create("pe_seq");
    uirb_seq           = Decoder_SBTX_uirb_idle_seq::type_id::create("uirb_seq");

    `uvm_info("DECODER_SBTX_VSEQ", "Starting active D2D forward scenario", UVM_LOW)

    // Parallel (fork ... join_any): control_active_seq + fifo_active_d2d_seq + pe_grant_seq + uirb_idle_seq
    fork
      if (p_sequencer.control_seqr != null) control_active_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.pe_seqr      != null) pe_seq.start(p_sequencer.pe_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_seq.start(p_sequencer.uirb_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
    if (p_sequencer.pe_seqr      != null) p_sequencer.pe_seqr.stop_sequences();
    if (p_sequencer.uirb_seqr    != null) p_sequencer.uirb_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_ACTIVE_D2D_FORWARD_VSEQ_SVH
