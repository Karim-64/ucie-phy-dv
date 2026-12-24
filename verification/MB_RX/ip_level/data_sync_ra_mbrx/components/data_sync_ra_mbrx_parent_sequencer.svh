`ifndef DATA_SYNC_RA_MBRX__PARENT_SEQUENCER_SVH
`define DATA_SYNC_RA_MBRX__PARENT_SEQUENCER_SVH

class data_sync_ra_mbrx_parent_sequencer extends uvm_sequencer #(data_sync_ra_mbrx_sequence_item);
  `uvm_component_utils(data_sync_ra_mbrx_parent_sequencer)


  data_sync_ra_mbrx_sequencer fast_sqr;
  data_sync_ra_mbrx_sequencer slow_sqr;

  function new(string name = "data_sync_ra_mbrx_parent_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction
endclass

`endif // DATA_SYNC_RA_MBRX__PARENT_SEQUENCER_SVH
