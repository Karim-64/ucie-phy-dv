`ifndef PERLANEID_GENERATOR_SEQUENCER_SVH
`define PERLANEID_GENERATOR_SEQUENCER_SVH

class PerLaneID_Generator_sequencer extends uvm_sequencer #(PerLaneID_Generator_sequence_item);
  `uvm_component_utils(PerLaneID_Generator_sequencer)

  uvm_analysis_port#(PerLaneID_Generator_sequence_item) seqr_aport;

  function new(string name = "PerLaneID_Generator_sequencer", uvm_component parent = null);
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

`endif // PERLANEID_GENERATOR_SEQUENCER_SVH
