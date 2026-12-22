`ifndef DECODER_SBTX_LOCAL_RAR_WRITE_VSEQ_SVH
`define DECODER_SBTX_LOCAL_RAR_WRITE_VSEQ_SVH

class Decoder_SBTX_local_rar_write_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_local_rar_write_vseq)

  Decoder_SBTX_control_active_seq     control_active_seq;
  Decoder_SBTX_fifo_local_rar_write_seq fifo_seq;
  Decoder_SBTX_uirb_reactive_seq      uirb_seq;
  Decoder_SBTX_pe_grant_seq           pe_seq;

  function new(string name = "Decoder_SBTX_local_rar_write_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    control_active_seq = Decoder_SBTX_control_active_seq::type_id::create("control_active_seq");
    fifo_seq           = Decoder_SBTX_fifo_local_rar_write_seq::type_id::create("fifo_seq");
    uirb_seq           = Decoder_SBTX_uirb_reactive_seq::type_id::create("uirb_seq");
    pe_seq             = Decoder_SBTX_pe_grant_seq::type_id::create("pe_seq");

    `uvm_info("DECODER_SBTX_VSEQ", "Starting local RAR write scenario", UVM_LOW)

    // Parallel (fork ... join_any): control_active_seq + fifo_local_rar_write_seq + uirb_reactive_seq + pe_grant_seq
    fork
      if (p_sequencer.control_seqr != null) control_active_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr      != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
    if (p_sequencer.uirb_seqr    != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr      != null) p_sequencer.pe_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_LOCAL_RAR_WRITE_VSEQ_SVH
