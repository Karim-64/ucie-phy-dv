`ifndef PER_LANE_MBRX_SEQUENCER_SVH
`define PER_LANE_MBRX_SEQUENCER_SVH

class per_lane_mbrx_sequencer extends uvm_sequencer #(per_lane_mbrx_sequence_item);
  `uvm_component_utils(per_lane_mbrx_sequencer)

  uvm_analysis_port#(per_lane_mbrx_sequence_item) seqr_aport;

  function new(string name = "per_lane_mbrx_sequencer", uvm_component parent = null);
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

`endif // PER_LANE_MBRX_SEQUENCER_SVH
