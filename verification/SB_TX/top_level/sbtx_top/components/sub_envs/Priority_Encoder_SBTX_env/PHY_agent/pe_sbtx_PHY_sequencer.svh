`ifndef PE_SBTX_PHY_SEQUENCER_SVH
`define PE_SBTX_PHY_SEQUENCER_SVH

class pe_sbtx_PHY_sequencer extends uvm_sequencer #(pe_sbtx_PHY_sequence_item);
  `uvm_component_utils(pe_sbtx_PHY_sequencer)

  uvm_analysis_port#(pe_sbtx_PHY_sequence_item) seqr_aport;
  uvm_analysis_port#(pe_sbtx_PHY_sequence_item) seqr_sb_aport;
  uvm_analysis_export#(pe_sbtx_PHY_sequence_item) seqr_aexport;
  uvm_analysis_imp#(pe_sbtx_PHY_sequence_item, pe_sbtx_PHY_sequencer) mon_resp_imp;
  uvm_tlm_analysis_fifo#(pe_sbtx_PHY_sequence_item) seqr_fifo;

  pe_sbtx_PHY_sequence_item pending_sb_item;

  function new(string name = "pe_sbtx_PHY_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr_aport = new("seqr_aport", this);
    seqr_sb_aport = new("seqr_sb_aport", this);
    seqr_aexport = new("seqr_aexport", this);
    mon_resp_imp = new("mon_resp_imp", this);
    seqr_fifo = new("seqr_fifo", this);
    pending_sb_item = null;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);
  endfunction

  // Automatically confirms acceptance of the previous en==1 beat using PHY_Resend_Req
  // (1-cycle latency from Priority_Encoder_SBTX): resend_req==0 -> accepted, forward to SB.
  function void write(pe_sbtx_PHY_sequence_item t);
    if (t == null)
      return;

    if (!t.rst_n) begin
      pending_sb_item = null;
      return;
    end

    if (pending_sb_item != null) begin
      if (t.resend_req === 1'b0)
        seqr_sb_aport.write(pending_sb_item);
      pending_sb_item = null;
    end

    if (t.en === 1'b1) begin
      pe_sbtx_PHY_sequence_item tmp = pe_sbtx_PHY_sequence_item::type_id::create("pending_sb_item");
      tmp.rst_n       = t.rst_n;
      tmp.en          = t.en;
      tmp.data_marker = t.data_marker;
      tmp.comp_marker = t.comp_marker;
      tmp.data        = t.data;
      pending_sb_item = tmp;
    end
  endfunction

  // Retained as a no-op for backward compatibility; forwarding is now gated automatically in write()
  function void send_to_sb(pe_sbtx_PHY_sequence_item item);
  endfunction
endclass

`endif // PE_SBTX_PHY_SEQUENCER_SVH
