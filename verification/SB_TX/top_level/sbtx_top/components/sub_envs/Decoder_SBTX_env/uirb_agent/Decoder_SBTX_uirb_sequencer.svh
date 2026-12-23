`ifndef DECODER_SBTX_UIRB_SEQUENCER_SVH
`define DECODER_SBTX_UIRB_SEQUENCER_SVH

class Decoder_SBTX_uirb_sequencer extends uvm_sequencer #(Decoder_SBTX_uirb_sequence_item);
  `uvm_component_utils(Decoder_SBTX_uirb_sequencer)

  // seqr_aport  : sequences publish the item they are driving to the monitor (mon_aimp)
  // seqr_aexport: monitor feedback (sampled responses) for reactive sequences
  uvm_analysis_port#(Decoder_SBTX_uirb_sequence_item) seqr_aport;
  uvm_analysis_export#(Decoder_SBTX_uirb_sequence_item) seqr_aexport;
  uvm_tlm_analysis_fifo#(Decoder_SBTX_uirb_sequence_item) seqr_fifo;

  uvm_analysis_export#(Decoder_SBTX_demux_sequence_item) demux_seqr_aexp;
  uvm_tlm_analysis_fifo#(Decoder_SBTX_demux_sequence_item) demux_seqr_fifo;

  function new(string name = "Decoder_SBTX_uirb_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
    seqr_aexport = new("seqr_aexport", this);
    seqr_fifo = new("seqr_fifo", this);

    demux_seqr_aexp = new("demux_seqr_aexp", this);
    demux_seqr_fifo = new("demux_seqr_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);
    demux_seqr_aexp.connect(demux_seqr_fifo.analysis_export);
  endfunction
endclass

`endif // DECODER_SBTX_UIRB_SEQUENCER_SVH
