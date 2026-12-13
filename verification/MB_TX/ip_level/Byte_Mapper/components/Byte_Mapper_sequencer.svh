`ifndef BYTE_MAPPER_SEQUENCER_SVH
`define BYTE_MAPPER_SEQUENCER_SVH

class Byte_Mapper_sequencer extends uvm_sequencer #(Byte_Mapper_sequence_item);
  `uvm_component_utils(Byte_Mapper_sequencer)

  uvm_analysis_port#(Byte_Mapper_sequence_item) seqr_aport;

  function new(string name = "Byte_Mapper_sequencer", uvm_component parent = null);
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

`endif // BYTE_MAPPER_SEQUENCER_SVH
