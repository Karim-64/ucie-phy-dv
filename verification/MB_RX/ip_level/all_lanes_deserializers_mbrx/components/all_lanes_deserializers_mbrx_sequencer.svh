`ifndef ALL_LANES_DESERIALIZERS_MBRX_SEQUENCER_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_SEQUENCER_SVH

class all_lanes_deserializers_mbrx_sequencer extends uvm_sequencer #(all_lanes_deserializers_mbrx_sequence_item);
  `uvm_component_utils(all_lanes_deserializers_mbrx_sequencer)

  uvm_analysis_port#(all_lanes_deserializers_mbrx_sequence_item) seqr_aport;

  function new(string name = "all_lanes_deserializers_mbrx_sequencer", uvm_component parent = null);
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

`endif // ALL_LANES_DESERIALIZERS_MBRX_SEQUENCER_SVH
