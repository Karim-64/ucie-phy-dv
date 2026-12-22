`ifndef DECODER_SBTX_FIFO_SEQUENCER_SVH
`define DECODER_SBTX_FIFO_SEQUENCER_SVH

class Decoder_SBTX_fifo_sequencer extends uvm_sequencer #(Decoder_SBTX_fifo_sequence_item);
  `uvm_component_utils(Decoder_SBTX_fifo_sequencer)

  // seqr_aport  : sequences publish the item they are driving to the monitor (mon_aimp)
  // seqr_aexport: monitor feedback (sampled responses) for reactive sequences
  uvm_analysis_port#(Decoder_SBTX_fifo_sequence_item) seqr_aport;
  uvm_analysis_export#(Decoder_SBTX_fifo_sequence_item) seqr_aexport;
  uvm_tlm_analysis_fifo#(Decoder_SBTX_fifo_sequence_item) seqr_fifo;

  // uvm_analysis_export#(Decoder_SBTX_fifo_sequence_item) drv_seqr_aexport;
  // uvm_tlm_analysis_fifo#(Decoder_SBTX_fifo_sequence_item) drv_seqr_fifo;

  function new(string name = "Decoder_SBTX_fifo_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
    seqr_aexport = new("seqr_aexport", this);
    seqr_fifo = new("seqr_fifo", this);

    // drv_seqr_aexport = new("drv_seqr_aexport", this);
    // drv_seqr_fifo = new("drv_seqr_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);

    // drv_seqr_aexport.connect(drv_seqr_fifo.analysis_export);
  endfunction
endclass

`endif // DECODER_SBTX_FIFO_SEQUENCER_SVH
