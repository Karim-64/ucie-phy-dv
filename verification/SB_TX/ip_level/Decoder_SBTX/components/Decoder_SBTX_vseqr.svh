`ifndef DECODER_SBTX_VSEQR_SVH
`define DECODER_SBTX_VSEQR_SVH

class Decoder_SBTX_vseqr extends uvm_sequencer;
  `uvm_component_utils(Decoder_SBTX_vseqr)

  Decoder_SBTX_control_sequencer control_seqr;
  Decoder_SBTX_fifo_sequencer fifo_seqr;
  Decoder_SBTX_uirb_sequencer uirb_seqr;
  Decoder_SBTX_pe_sequencer pe_seqr;

  function new(string name = "Decoder_SBTX_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

`endif // DECODER_SBTX_VSEQR_SVH
