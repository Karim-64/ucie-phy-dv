`ifndef TX_CONTROLLER_SEQUENCER_SVH
`define TX_CONTROLLER_SEQUENCER_SVH

class TX_Controller_sequencer extends uvm_sequencer #(TX_Controller_driver_sequence_item);
  `uvm_component_utils(TX_Controller_sequencer)

  uvm_analysis_port#(TX_Controller_driver_sequence_item) seqr_aport;
  uvm_tlm_analysis_fifo#(TX_Controller_mon_sequence_item) mon_analysis_fifo;

  function new(string name = "TX_Controller_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
    mon_analysis_fifo = new("mon_analysis_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction
endclass

`endif // TX_CONTROLLER_SEQUENCER_SVH
