`ifndef VALID_CHECKER_MBRX_VSEQR_SVH
`define VALID_CHECKER_MBRX_VSEQR_SVH

class valid_checker_mbrx_vseqr extends uvm_sequencer;
  `uvm_component_utils(valid_checker_mbrx_vseqr)

  valid_checker_mbrx_VC_sequencer VC_seqr;

  function new(string name = "valid_checker_mbrx_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_VSEQR_SVH
