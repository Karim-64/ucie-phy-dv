`ifndef MBRX_TOP_ERR_THRESH_SEQUENCER_SVH
`define MBRX_TOP_ERR_THRESH_SEQUENCER_SVH

// ACTIVE (not reactive) LCLK sequencer driving MR_IF.Error_Threshold[15:0].
class mbrx_top_err_thresh_sequencer extends uvm_sequencer #(mbrx_top_err_thresh_seq_item);
  `uvm_component_utils(mbrx_top_err_thresh_sequencer)

  uvm_analysis_port #(mbrx_top_err_thresh_seq_item) seqr_aport;

  function new(string name = "mbrx_top_err_thresh_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
  endfunction
endclass

`endif // MBRX_TOP_ERR_THRESH_SEQUENCER_SVH
