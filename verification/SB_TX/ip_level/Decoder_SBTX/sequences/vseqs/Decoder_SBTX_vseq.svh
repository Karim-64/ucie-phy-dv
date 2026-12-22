`ifndef DECODER_SBTX_VSEQ_SVH
`define DECODER_SBTX_VSEQ_SVH

class Decoder_SBTX_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(Decoder_SBTX_vseq)
  `uvm_declare_p_sequencer(Decoder_SBTX_vseqr)

  Decoder_SBTX_control_base_seq control_init_seq;
  Decoder_SBTX_fifo_base_seq    fifo_init_seq;
  Decoder_SBTX_uirb_base_seq    uirb_init_seq;
  Decoder_SBTX_pe_base_seq      pe_init_seq;

  function new(string name = "Decoder_SBTX_vseq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), $sformatf("Starting %s", get_type_name()), UVM_LOW)

    // control_init_seq = Decoder_SBTX_control_base_seq::type_id::create("control_init_seq");
    fifo_init_seq    = Decoder_SBTX_fifo_base_seq::type_id::create("fifo_init_seq");
    uirb_init_seq    = Decoder_SBTX_uirb_base_seq::type_id::create("uirb_init_seq");
    pe_init_seq      = Decoder_SBTX_pe_base_seq::type_id::create("pe_init_seq");

    // Initialize all interfaces (control reset + non-control idle) at t=0
    fork
      // if (p_sequencer.control_seqr != null) control_init_seq.start(p_sequencer.control_seqr);
      if (p_sequencer.fifo_seqr    != null) fifo_init_seq.start(p_sequencer.fifo_seqr);
      if (p_sequencer.uirb_seqr    != null) uirb_init_seq.start(p_sequencer.uirb_seqr);
      if (p_sequencer.pe_seqr      != null) pe_init_seq.start(p_sequencer.pe_seqr);
    join
  endtask
endclass

`endif // DECODER_SBTX_VSEQ_SVH
