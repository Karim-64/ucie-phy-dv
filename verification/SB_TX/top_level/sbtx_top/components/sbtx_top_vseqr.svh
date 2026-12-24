`ifndef SBTX_TOP_VSEQR_SVH
`define SBTX_TOP_VSEQR_SVH

class sbtx_top_vseqr extends uvm_sequencer;
  `uvm_component_utils(sbtx_top_vseqr)

  sbtx_top_ctrl_sequencer        ctrl_seqr;
  sbtx_top_sbrx_sbinit_sequencer sbrx_sbinit_seqr;
  wr_control_sbtx_sequencer      wr_control_seqr;
  Decoder_SBTX_uirb_sequencer    decoder_uirb_seqr;
  pe_sbtx_PHY_sequencer          pe_phy_seqr;

  function new(string name = "sbtx_top_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

`endif // SBTX_TOP_VSEQR_SVH
