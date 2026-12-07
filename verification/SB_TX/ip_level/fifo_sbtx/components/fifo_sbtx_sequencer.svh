`ifndef FIFO_SBTX_SEQUENCER_SVH
`define FIFO_SBTX_SEQUENCER_SVH

class FIFO_SBTX_sequencer extends uvm_sequencer #(FIFO_SBTX_sequence_item);
  `uvm_component_utils(FIFO_SBTX_sequencer)

  uvm_analysis_port#(FIFO_SBTX_sequence_item) seqr_aport;

  function new(string name = "FIFO_SBTX_sequencer", uvm_component parent = null);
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

`endif // FIFO_SBTX_SEQUENCER_SVH
