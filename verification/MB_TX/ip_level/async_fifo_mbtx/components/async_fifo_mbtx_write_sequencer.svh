`ifndef ASYNC_FIFO_MBTX_WRITE_SEQUENCER_SVH
`define ASYNC_FIFO_MBTX_WRITE_SEQUENCER_SVH

class async_fifo_mbtx_write_sequencer extends uvm_sequencer #(async_fifo_mbtx_sequence_item);
  `uvm_component_utils(async_fifo_mbtx_write_sequencer)

  uvm_analysis_port#(async_fifo_mbtx_sequence_item) seqr_aport;

  function new(string name = "async_fifo_mbtx_write_sequencer", uvm_component parent = null);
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

`endif // ASYNC_FIFO_MBTX_WRITE_SEQUENCER_SVH
