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
  bit arm_hdr;
  bit arm_data;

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
    arm_hdr  = 1'b0;
    arm_data = 1'b0;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    seqr_aexport.connect(seqr_fifo.analysis_export);
  endfunction

  // Tracks Priority_Encoder_SBTX 1-cycle grant latency & 2-cycle Priority_Lock:
  //   Cycle N   : en == 1 arms header capture (arm_hdr = 1)
  //   Cycle N+1 : if resend_req == 0, forward t.data as header (and arm_data if data_marker == 1)
  //   Cycle N+2 : if arm_data == 1, forward t.data as payload (data_marker = 0)
  function void write(pe_sbtx_PHY_sequence_item t);
    pe_sbtx_PHY_sequence_item out_item;

    if (t == null)
      return;

    if (!t.rst_n) begin
      pending_sb_item = null;
      arm_hdr  = 1'b0;
      arm_data = 1'b0;
      return;
    end

    // 1. Cycle N+2: forward 2nd word (payload) of a locked 2-phase PHY message
    if (arm_data) begin
      out_item = pe_sbtx_PHY_sequence_item::type_id::create("phy_sb_data");
      out_item.rst_n       = t.rst_n;
      out_item.en          = 1'b1;
      out_item.data_marker = 1'b0;
      out_item.comp_marker = 1'b0;
      out_item.data        = t.data;
      seqr_sb_aport.write(out_item);
      arm_data = 1'b0;
      arm_hdr  = 1'b0;
      return;
    end

    // 2. Cycle N+1: confirm grant via resend_req == 0 and forward header word (live t.data)
    if (arm_hdr) begin
      arm_hdr = 1'b0;
      if (t.resend_req === 1'b0) begin
        out_item = pe_sbtx_PHY_sequence_item::type_id::create("phy_sb_hdr");
        out_item.rst_n       = t.rst_n;
        out_item.en          = 1'b1;
        out_item.data_marker = t.data_marker;
        out_item.comp_marker = 1'b0;
        out_item.data        = t.data;
        seqr_sb_aport.write(out_item);
        if (t.data_marker === 1'b1) begin
          arm_data = 1'b1;
          return;
        end
      end
    end

    // 3. Cycle N: arm next grant when en == 1
    if (t.en === 1'b1) begin
      arm_hdr = 1'b1;
    end
  endfunction

  // Retained as a no-op for backward compatibility; forwarding is now gated automatically in write()
  function void send_to_sb(pe_sbtx_PHY_sequence_item item);
  endfunction
endclass

`endif // PE_SBTX_PHY_SEQUENCER_SVH
