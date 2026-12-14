`ifndef VALTRAIN_GENERATOR_SEQUENCER_SVH
`define VALTRAIN_GENERATOR_SEQUENCER_SVH

class VALTRAIN_Generator_sequencer extends uvm_sequencer #(VALTRAIN_Generator_sequence_item);
  `uvm_component_utils(VALTRAIN_Generator_sequencer)

  uvm_analysis_port#(VALTRAIN_Generator_sequence_item) seqr_aport;

  function new(string name = "VALTRAIN_Generator_sequencer", uvm_component parent = null);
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

`endif // VALTRAIN_GENERATOR_SEQUENCER_SVH
