`ifndef TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCER_SVH
`define TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCER_SVH

class toggle_synchronizer_virtual_sequencer extends uvm_sequencer;
  `uvm_component_utils(toggle_synchronizer_virtual_sequencer)

  toggle_synchronizer_slow_sequencer slow_seqr;
  toggle_synchronizer_fast_sequencer fast_seqr;

  function new(string name = "toggle_synchronizer_virtual_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_VIRTUAL_SEQUENCER_SVH
