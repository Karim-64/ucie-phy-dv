`ifndef DECODER_SBTX_NON_ACTIVE_REMOTE_RAR_UR_VSEQ_SVH
`define DECODER_SBTX_NON_ACTIVE_REMOTE_RAR_UR_VSEQ_SVH

class Decoder_SBTX_non_active_remote_rar_ur_vseq extends Decoder_SBTX_vseq;
  `uvm_object_utils(Decoder_SBTX_non_active_remote_rar_ur_vseq)

  Decoder_SBTX_control_non_active_seq       control_non_active_seq;
  Decoder_SBTX_fifo_non_active_remote_rar_seq fifo_seq;

  function new(string name = "Decoder_SBTX_non_active_remote_rar_ur_vseq");
    super.new(name);
  endfunction

  task body();
    super.body();
    control_non_active_seq = Decoder_SBTX_control_non_active_seq::type_id::create("control_non_active_seq");
    fifo_seq               = Decoder_SBTX_fifo_non_active_remote_rar_seq::type_id::create("fifo_seq");

    `uvm_info("DECODER_SBTX_VSEQ", "Starting non-ACTIVE remote RAR UR scenario", UVM_LOW)

    // Parallel (fork ... join_any): control_non_active_seq + fifo_non_active_remote_rar_seq (uirb/pe remain idle 0)
    fork
      if (p_sequencer.control_seqr != null) control_non_active_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_seq.start(p_sequencer.fifo_seqr);
    join_any
    disable fork;
    if (p_sequencer.control_seqr != null) p_sequencer.control_seqr.stop_sequences();
  endtask
endclass

`endif // DECODER_SBTX_NON_ACTIVE_REMOTE_RAR_UR_VSEQ_SVH
