`ifndef DEMAPPER_MBRX_VSEQR_SVH
`define DEMAPPER_MBRX_VSEQR_SVH

class Demapper_MBRX_vseqr extends uvm_sequencer;
  `uvm_component_utils(Demapper_MBRX_vseqr)

  Demapper_MBRX_MB_sequencer MB_seqr;
  Demapper_MBRX_LCLK_sequencer LCLK_seqr;

  function new(string name = "Demapper_MBRX_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

`endif // DEMAPPER_MBRX_VSEQR_SVH
