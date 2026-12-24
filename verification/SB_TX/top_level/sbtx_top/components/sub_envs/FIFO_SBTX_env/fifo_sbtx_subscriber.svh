`ifndef FIFO_SBTX_SUBSCRIBER_SVH
`define FIFO_SBTX_SUBSCRIBER_SVH

class FIFO_SBTX_subscriber extends uvm_subscriber #(FIFO_SBTX_sequence_item);
  `uvm_component_utils(FIFO_SBTX_subscriber)

  // Handle to the transaction currently being sampled.
  FIFO_SBTX_sequence_item cov_tr;

  // TLM ports for combined FIFO + WR_Control + Decoder sampling
  uvm_analysis_export#(wr_control_sbtx_sequence_item) sub_wr_control_aexport;
  uvm_analysis_export#(Decoder_SBTX_fifo_sequence_item) sub_decoder_aexport;

  uvm_tlm_analysis_fifo#(FIFO_SBTX_sequence_item) sub_fifo;
  uvm_tlm_analysis_fifo#(wr_control_sbtx_sequence_item) sub_wr_control_fifo;
  uvm_tlm_analysis_fifo#(Decoder_SBTX_fifo_sequence_item) sub_decoder_fifo;

  // ---------------------------------------------------------------------
  // Covergroup 1: Reset Coverage (FIFO_TC01, FIFO_TC05)
  // ---------------------------------------------------------------------
  covergroup cg_fifo_reset;
    option.per_instance = 1;

    // FIFO_TC01: sampled unconditionally
    cp_rst_n: coverpoint cov_tr.rst_n {
      bins rst_active     = {1'b0};
      bins rst_deasserted = {1'b1};
    }

    // FIFO_TC05: sampled unconditionally
    cp_rst_phase: coverpoint {cov_tr.rst_n, cov_tr.wr_en, cov_tr.rd_en} {
      bins rst_in_idle               = {3'b000};
      bins rst_in_active_rd          = {3'b001};
      bins rst_in_active_wr          = {3'b010};
      bins rst_in_simultaneous_wr_rd = {3'b011};
    }
  endgroup : cg_fifo_reset

  // ---------------------------------------------------------------------
  // Covergroup 2: Data Path Coverage (FIFO_TC02, TC04, TC06, TC09)
  // ---------------------------------------------------------------------
  covergroup cg_fifo_data_path;
    option.per_instance = 1;

    // FIFO_TC02: sampled iff (rst_n)
    cp_push_pop: coverpoint {cov_tr.wr_en, cov_tr.rd_en} iff (cov_tr.rst_n) {
      bins single_push = {2'b10};
      bins single_pop  = {2'b01};
      bins burst_push  = (2'b10 => 2'b10);
      bins burst_pop   = (2'b01 => 2'b01);
    }

    // FIFO_TC04: sampled iff (rst_n) - uses !empty in place of internal count > 0
    cp_simultaneous_rw: coverpoint (cov_tr.wr_en && cov_tr.rd_en && !cov_tr.empty) iff (cov_tr.rst_n) {
      bins simultaneous_wr_rd = {1'b1};
    }

    // FIFO_TC06: sampled iff (rst_n) - uses empty in place of internal count == 0
    cp_underflow: coverpoint (cov_tr.rd_en && cov_tr.empty) iff (cov_tr.rst_n) {
      bins underflow_attempt = {1'b1};
    }

  endgroup : cg_fifo_data_path

  // ---------------------------------------------------------------------
  // Covergroup 3: Control & Arbitration Coverage (FIFO_TC03, TC07, TC08)
  // ---------------------------------------------------------------------
  covergroup cg_fifo_control;
    option.per_instance = 1;

    // FIFO_TC03: sampled iff (rst_n)
    cp_priority_arb: coverpoint {cov_tr.wr_en, cov_tr.comp_marker, cov_tr.req_resp_marker, cov_tr.reg_acc_marker} iff (cov_tr.rst_n) {
      bins low_pri_queued       = {4'b1001};
      bins mixed_priority_burst = (4'b1001 => 4'b1100, 4'b1010), (4'b1100, 4'b1010 => 4'b1001);
    }

    // FIFO_TC07: sampled iff (rst_n)
    cp_atomicity: coverpoint {cov_tr.wr_en, cov_tr.data_marker} iff (cov_tr.rst_n) {
      bins header_data_pair = (2'b11 => 2'b10);
    }

    // FIFO_TC08: sampled iff (rd_ack && rst_n)
    cp_data_marker: coverpoint {cov_tr.data_marker_out, cov_tr.reg_acc_marker_out, cov_tr.comp_marker_out} iff (cov_tr.rd_ack && cov_tr.rst_n) {
      wildcard bins comp_with_data    = {3'b101};
      wildcard bins reg_acc_with_data = {3'b110};
    }

  endgroup : cg_fifo_control

  // ---------------------------------------------------------------------
  // Covergroup 4: Header Opcode & MsgCode with Corresponding Markers
  // ---------------------------------------------------------------------
  covergroup cg_fifo_pkt_format;
    option.per_instance = 1;

    // Sampled on active writes using only DUT interface signals
    cp_opcode: coverpoint cov_tr.data_in[4:0] iff (cov_tr.rst_n && cov_tr.wr_en) {
      bins mem_rd_32b    = {SB_MEM_RD_32B};
      bins cfg_rd_32b    = {SB_CFG_RD_32B};
      bins mem_rd_64b    = {SB_MEM_RD_64B};
      bins cfg_rd_64b    = {SB_CFG_RD_64B};
      bins mem_wr_32b    = {SB_MEM_WR_32B};
      bins cfg_wr_32b    = {SB_CFG_WR_32B};
      bins mem_wr_64b    = {SB_MEM_WR_64B};
      bins cfg_wr_64b    = {SB_CFG_WR_64B};
      bins cmpl_no_data  = {SB_CMPL_NO_DATA};
      bins cmpl_32b_data = {SB_CMPL_WITH_32B_DATA};
      bins cmpl_64b_data = {SB_CMPL_WITH_64B_DATA};
      bins msg_no_data   = {SB_MSG_NO_DATA};
      bins msg_64b_data  = {SB_MSG_WITH_64B_DATA};
    }

    cp_opcode_markers: coverpoint {cov_tr.data_marker, cov_tr.reg_acc_marker, cov_tr.reg_acc_data_marker, cov_tr.comp_marker, cov_tr.req_resp_marker}
      iff (cov_tr.rst_n && cov_tr.wr_en) {
      bins rar_32b_rd_m   = {5'b01000};
      bins rar_64b_rd_m   = {5'b01100};
      bins rar_wr_m       = {5'b11000};
      bins comp_no_data_m = {5'b00010};
      bins comp_data_m    = {5'b10010};
      bins msg_req_resp_m = {5'b00001};
      bins msg_data_m     = {5'b10000};
      bins msg_other_m    = {5'b00000};
    }

    cx_opcode_x_markers: cross cp_opcode, cp_opcode_markers {
      ignore_bins invalid_rar_32b_rd = binsof(cp_opcode) intersect {SB_MEM_RD_32B, SB_CFG_RD_32B} && !binsof(cp_opcode_markers.rar_32b_rd_m);
      ignore_bins invalid_rar_64b_rd = binsof(cp_opcode) intersect {SB_MEM_RD_64B, SB_CFG_RD_64B} && !binsof(cp_opcode_markers.rar_64b_rd_m);
      ignore_bins invalid_rar_wr     = binsof(cp_opcode) intersect {SB_MEM_WR_32B, SB_CFG_WR_32B, SB_MEM_WR_64B, SB_CFG_WR_64B} && !binsof(cp_opcode_markers.rar_wr_m);
      ignore_bins invalid_cmp_nd     = binsof(cp_opcode.cmpl_no_data) && !binsof(cp_opcode_markers.comp_no_data_m);
      ignore_bins invalid_cmp_d      = binsof(cp_opcode) intersect {SB_CMPL_WITH_32B_DATA, SB_CMPL_WITH_64B_DATA} && !binsof(cp_opcode_markers.comp_data_m);
      ignore_bins invalid_msg_d      = binsof(cp_opcode.msg_64b_data) && !binsof(cp_opcode_markers.msg_data_m);
      ignore_bins invalid_msg_nd     = binsof(cp_opcode.msg_no_data) && !binsof(cp_opcode_markers) intersect {5'b00001, 5'b00000};
    }

    // Message Code [21:14] for Message_Without_Data headers (drives req_resp_marker vs other)
    cp_msgcode_type: coverpoint cov_tr.data_in[21:14]
      iff (cov_tr.rst_n && cov_tr.wr_en && (cov_tr.data_in[4:0] == SB_MSG_NO_DATA)) {
      bins req_resp_codes     = req_resp_msgcodes;
      bins non_req_resp_codes = non_req_resp_msgcodes;
    }

    cp_msg_markers: coverpoint {cov_tr.data_marker, cov_tr.reg_acc_marker, cov_tr.reg_acc_data_marker, cov_tr.comp_marker, cov_tr.req_resp_marker}
      iff (cov_tr.rst_n && cov_tr.wr_en && (cov_tr.data_in[4:0] == SB_MSG_NO_DATA)) {
      bins msg_req_resp_m = {5'b00001};
      bins msg_other_m    = {5'b00000};
    }

    cx_msgcode_x_markers: cross cp_msgcode_type, cp_msg_markers {
      ignore_bins invalid_rr     = binsof(cp_msgcode_type.req_resp_codes)     && !binsof(cp_msg_markers.msg_req_resp_m);
      ignore_bins invalid_non_rr = binsof(cp_msgcode_type.non_req_resp_codes) && !binsof(cp_msg_markers.msg_other_m);
    }

  endgroup : cg_fifo_pkt_format

  function new(string name = "FIFO_SBTX_subscriber", uvm_component parent = null);
    super.new(name, parent);
    cg_fifo_reset     = new();
    cg_fifo_data_path = new();
    cg_fifo_control   = new();
    cg_fifo_pkt_format = new();
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sub_wr_control_aexport = new("sub_wr_control_aexport", this);
    sub_decoder_aexport    = new("sub_decoder_aexport", this);
    sub_fifo               = new("sub_fifo", this);
    sub_wr_control_fifo    = new("sub_wr_control_fifo", this);
    sub_decoder_fifo       = new("sub_decoder_fifo", this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sub_wr_control_aexport.connect(sub_wr_control_fifo.analysis_export);
    sub_decoder_aexport.connect(sub_decoder_fifo.analysis_export);
  endfunction : connect_phase

  function void write(FIFO_SBTX_sequence_item t);
    if (t == null) begin
      `uvm_error("FIFO_SBTX_COV", "Received a null transaction")
      return;
    end
    sub_fifo.analysis_export.write(t);
  endfunction : write

  task run_phase(uvm_phase phase);
    FIFO_SBTX_sequence_item         fifo_item;
    wr_control_sbtx_sequence_item   wr_ctrl_item;
    Decoder_SBTX_fifo_sequence_item dec_item;

    super.run_phase(phase);
    forever begin
      sub_fifo.get(fifo_item);
      sub_wr_control_fifo.get(wr_ctrl_item);
      sub_decoder_fifo.get(dec_item);

      cov_tr                     = new fifo_item;
      cov_tr.rst_n               = wr_ctrl_item.RST_n;
      cov_tr.wr_en               = wr_ctrl_item.FIFO_WR;
      cov_tr.data_in             = wr_ctrl_item.Interface_Message;
      cov_tr.data_marker         = wr_ctrl_item.Data_Marker;
      cov_tr.reg_acc_marker      = wr_ctrl_item.Reg_Acc_Marker;
      cov_tr.reg_acc_data_marker = wr_ctrl_item.Reg_Acc_Data_Marker;
      cov_tr.comp_marker         = wr_ctrl_item.Comp_Marker;
      cov_tr.req_resp_marker     = wr_ctrl_item.Req_Resp_Marker;
      cov_tr.rd_en               = dec_item.rd_en;

      cg_fifo_reset.sample();
      cg_fifo_data_path.sample();
      cg_fifo_control.sample();
      cg_fifo_pkt_format.sample();
    end
  endtask : run_phase

endclass : FIFO_SBTX_subscriber

`endif // FIFO_SBTX_SUBSCRIBER_SVH
