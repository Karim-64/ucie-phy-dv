`ifndef DECODER_SBTX_MID_RESET_VSEQ_SVH
`define DECODER_SBTX_MID_RESET_VSEQ_SVH

class Decoder_SBTX_mid_reset_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_mid_reset_vseq)

  Decoder_SBTX_control_mid_reset_seq ctrl_seq;
  Decoder_SBTX_fifo_reset_target_seq fifo_seq;
  Decoder_SBTX_uirb_slow_seq         uirb_seq;
  Decoder_SBTX_pe_hold_seq           pe_seq;

  function new(string name = "Decoder_SBTX_mid_reset_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    ctrl_seq         = Decoder_SBTX_control_mid_reset_seq::type_id::create("ctrl_seq");
    fifo_seq         = Decoder_SBTX_fifo_reset_target_seq::type_id::create("fifo_seq");
    uirb_seq         = Decoder_SBTX_uirb_slow_seq::type_id::create("uirb_seq");
    pe_seq           = Decoder_SBTX_pe_hold_seq::type_id::create("pe_seq");

    `uvm_info("DECODER_SBTX_VSEQ", "Starting mid-reset scenario", UVM_LOW)

    fork
      begin
        fork
          if (p_sequencer.control_seqr != null) ctrl_seq.start(p_sequencer.control_seqr);
          if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
        join
      end
      if (p_sequencer.uirb_seqr != null) uirb_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr   != null) pe_seq.start(p_sequencer.pe_seqr);
    join_any
    disable fork;
    if (p_sequencer.uirb_seqr != null) p_sequencer.uirb_seqr.stop_sequences();
    if (p_sequencer.pe_seqr   != null) p_sequencer.pe_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_MID_RESET_VSEQ_SVH
