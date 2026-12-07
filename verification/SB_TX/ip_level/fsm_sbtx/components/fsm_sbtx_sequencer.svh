`ifndef FSM_SBTX_SEQUENCER_SVH
`define FSM_SBTX_SEQUENCER_SVH

class fsm_sbtx_sequencer extends uvm_sequencer #(fsm_sbtx_sequence_item);
  `uvm_component_utils(fsm_sbtx_sequencer)

  uvm_analysis_port#(fsm_sbtx_sequence_item) seqr_aport;

  // Virtual interfaces exposed to sequences via p_sequencer for BFM/alarm sync
  virtual fsm_sbtx_if#() vif;
  virtual fifo_bfm_if    fifo_vif;

  function new(string name = "fsm_sbtx_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction
endclass

`endif // FSM_SBTX_SEQUENCER_SVH
