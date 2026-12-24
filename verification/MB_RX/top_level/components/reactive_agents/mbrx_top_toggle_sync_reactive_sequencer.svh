`ifndef MBRX_TOP_TOGGLE_SYNC_REACTIVE_SEQUENCER_SVH
`define MBRX_TOP_TOGGLE_SYNC_REACTIVE_SEQUENCER_SVH

// Extends leaf toggle_synchronizer_slow_sequencer with reactive analysis FIFO
// so mbrx_top_vseq can await detec_succ / valid_frame_error pulses on LCLK.
class mbrx_top_toggle_sync_reactive_sequencer extends toggle_synchronizer_slow_sequencer;
  `uvm_component_utils(mbrx_top_toggle_sync_reactive_sequencer)

  uvm_analysis_export   #(toggle_synchronizer_slow_sequence_item) seqr_aexport;
  uvm_tlm_analysis_fifo #(toggle_synchronizer_slow_sequence_item) seqr_fifo;

  function new(string name = "mbrx_top_toggle_sync_reactive_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aexport = new("seqr_aexport", this);
    seqr_fifo    = new("seqr_fifo", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);
  endfunction
endclass

`endif // MBRX_TOP_TOGGLE_SYNC_REACTIVE_SEQUENCER_SVH
