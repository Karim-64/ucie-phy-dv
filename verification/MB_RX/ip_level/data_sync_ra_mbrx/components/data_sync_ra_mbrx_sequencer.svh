`ifndef DATA_SYNC_RA_MBRX_SEQUENCER_SVH
`define DATA_SYNC_RA_MBRX_SEQUENCER_SVH

class data_sync_ra_mbrx_sequencer extends uvm_sequencer #(data_sync_ra_mbrx_sequence_item);
  `uvm_component_utils(data_sync_ra_mbrx_sequencer)

  uvm_analysis_port#(data_sync_ra_mbrx_sequence_item)     seqr_aport;
  uvm_analysis_export#(data_sync_ra_mbrx_sequence_item)   seqr_aexport;
  uvm_tlm_analysis_fifo#(data_sync_ra_mbrx_sequence_item) seqr_fifo;

  function new(string name = "data_sync_ra_mbrx_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport   = new("seqr_aport", this);
    seqr_aexport = new("seqr_aexport", this);
    seqr_fifo    = new("seqr_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);
  endfunction
endclass

`endif // DATA_SYNC_RA_MBRX_SEQUENCER_SVH
