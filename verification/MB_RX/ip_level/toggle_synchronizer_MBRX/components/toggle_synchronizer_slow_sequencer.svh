`ifndef TOGGLE_SYNCHRONIZER_SLOW_SEQUENCER_SVH
`define TOGGLE_SYNCHRONIZER_SLOW_SEQUENCER_SVH

class toggle_synchronizer_slow_sequencer extends uvm_sequencer #(toggle_synchronizer_slow_sequence_item);
  `uvm_component_utils(toggle_synchronizer_slow_sequencer)

  uvm_analysis_port#(toggle_synchronizer_slow_sequence_item) seqr_aport;

  function new(string name = "toggle_synchronizer_slow_sequencer", uvm_component parent = null);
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

`endif // TOGGLE_SYNCHRONIZER_SLOW_SEQUENCER_SVH
