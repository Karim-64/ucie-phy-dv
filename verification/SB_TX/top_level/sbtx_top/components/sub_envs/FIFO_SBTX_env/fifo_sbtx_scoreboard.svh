`ifndef FIFO_SBTX_SCOREBOARD_SVH
`define FIFO_SBTX_SCOREBOARD_SVH

class FIFO_SBTX_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(FIFO_SBTX_scoreboard)
  uvm_analysis_export#(FIFO_SBTX_sequence_item) sb_aexp;
  uvm_analysis_export#(wr_control_sbtx_sequence_item) sb_wr_control_aexport;
  uvm_analysis_export#(Decoder_SBTX_fifo_sequence_item) sb_decoder_aexport;

  uvm_tlm_analysis_fifo#(FIFO_SBTX_sequence_item) sb_fifo;
  uvm_tlm_analysis_fifo#(wr_control_sbtx_sequence_item) sb_wr_control_fifo;
  uvm_tlm_analysis_fifo#(Decoder_SBTX_fifo_sequence_item) sb_decoder_fifo;

  FIFO_SBTX_sequence_item prev_item, item;
  int pass_count = 0;
  int fail_count = 0;

  FIFO_SBTX_sequence_item compl_queue[$];           // completions -> highest priority
  FIFO_SBTX_sequence_item req_resp_queue[$];        // high priority
  FIFO_SBTX_sequence_item rar_and_other_queue[$];   // register access requests -> lowest priority

  bit in_compl_wr, in_req_resp_wr, in_rar_wr, in_other_wr;
  bit in_compl_rd, in_req_resp_rd, in_rar_or_other_rd;
  bit is_data_phase = 0;
  bit has_data = 0;

  // reference outputs
  logic [FIFO_WIDTH-1:0] data_ref;
  logic data_marker_ref;
  logic reg_marker_ref;
  logic reg_data_marker_ref;
  logic comp_marker_ref;
  logic empty_ref;
  logic rd_ack_ref;

  function new(string name = "FIFO_SBTX_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aexp = new("sb_aexp", this);
    sb_wr_control_aexport = new("sb_wr_control_aexport", this);
    sb_decoder_aexport = new("sb_decoder_aexport", this);
    sb_fifo = new("sb_fifo", this);
    sb_wr_control_fifo = new("sb_wr_control_fifo", this);
    sb_decoder_fifo = new("sb_decoder_fifo", this);
    prev_item = null;
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aexp.connect(sb_fifo.analysis_export);
    sb_wr_control_aexport.connect(sb_wr_control_fifo.analysis_export);
    sb_decoder_aexport.connect(sb_decoder_fifo.analysis_export);
  endfunction

  task get_combined_item(output FIFO_SBTX_sequence_item combined_item);
    FIFO_SBTX_sequence_item         fifo_item;
    wr_control_sbtx_sequence_item   wr_ctrl_item;
    Decoder_SBTX_fifo_sequence_item dec_item;

    sb_fifo.get(fifo_item);
    sb_wr_control_fifo.get(wr_ctrl_item);
    sb_decoder_fifo.get(dec_item);

    combined_item = new fifo_item;
    combined_item.rst_n               = wr_ctrl_item.RST_n;
    combined_item.wr_en               = wr_ctrl_item.FIFO_WR;
    combined_item.data_in             = wr_ctrl_item.Interface_Message;
    combined_item.data_marker         = wr_ctrl_item.Data_Marker;
    combined_item.reg_acc_marker      = wr_ctrl_item.Reg_Acc_Marker;
    combined_item.reg_acc_data_marker = wr_ctrl_item.Reg_Acc_Data_Marker;
    combined_item.comp_marker         = wr_ctrl_item.Comp_Marker;
    combined_item.req_resp_marker     = wr_ctrl_item.Req_Resp_Marker;
    combined_item.rd_en               = dec_item.rd_en;
  endtask

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    get_combined_item(prev_item);
    get_combined_item(prev_item);
    forever begin
      get_combined_item(item);
      if(!item.rst_n) begin
        data_ref = '0;
        data_marker_ref = '0;
        reg_marker_ref = '0;
        reg_data_marker_ref = '0;
        comp_marker_ref = '0;
        empty_ref = '1;
        rd_ack_ref = '0;

        compl_queue.delete();
        req_resp_queue.delete();
        rar_and_other_queue.delete();

        is_data_phase = 0;
        has_data = 0;
        in_compl_wr = 0;
        in_compl_rd = 0;
        in_req_resp_wr = 0;
        in_req_resp_rd = 0;
        in_rar_wr = 0;
        in_other_wr = 0;
        in_rar_or_other_rd = 0;

        fifo_status.compl_in_fifo = 1'b0;
        fifo_status.req_resp_in_fifo = 0;
        fifo_status.total_credits = 32;
      end
      else reference;
      check_item;
      prev_item = new item;
    end
  endtask

  function void reference;
  FIFO_SBTX_sequence_item out;

  int total_occupancy = compl_queue.size() + req_resp_queue.size() + rar_and_other_queue.size();
  bit was_empty = (total_occupancy == 0);
  bit was_full = (fifo_status.total_credits == 0);
  bit locked_empty = has_data ? (in_compl_rd ? (compl_queue.size() == 0) :
                                (in_req_resp_rd ? (req_resp_queue.size() == 0) :
                                                  (rar_and_other_queue.size() == 0)))
                              : was_empty;

  // Completions use dedicated memory and do not consume credits;
  // data phase continues an already-admitted 2-beat message;
  // non-completion headers require available credits (total_credits > 0).
  bit can_read = prev_item.rst_n && prev_item.rd_en && !locked_empty;
  bit can_write = prev_item.rst_n && prev_item.wr_en &&
                  (!was_full || prev_item.comp_marker || is_data_phase);

  rd_ack_ref = '0; // remains 0 until assigned by an upcoming read

  // Read
  if(can_read) begin
    if(!has_data) begin
      if(compl_queue.size() > 0) begin
        out = compl_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        if(out.data_marker)begin
          in_compl_rd = '1;
          has_data = '1;
        end
        else
          fifo_status.compl_in_fifo = 1'b0;
      end
      else if(req_resp_queue.size() > 0) begin
        out = req_resp_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        if(out.data_marker)begin
          in_req_resp_rd = '1;
          has_data = '1;
        end
        else begin
          if (fifo_status.req_resp_in_fifo > 0) fifo_status.req_resp_in_fifo--;
          fifo_status.total_credits++;
        end
      end
      else if(rar_and_other_queue.size() > 0) begin
        out = rar_and_other_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        if(out.data_marker)begin
          in_rar_or_other_rd = '1;
          has_data = '1;
        end
        else begin
          fifo_status.total_credits++;
        end
      end
    end
    else if(has_data) begin
      has_data = '0;
      if(in_compl_rd) begin
        in_compl_rd = 0;
        out = compl_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        fifo_status.compl_in_fifo = 1'b0;
      end
      else if(in_req_resp_rd) begin
        in_req_resp_rd = 0;
        out = req_resp_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        if (fifo_status.req_resp_in_fifo > 0) fifo_status.req_resp_in_fifo--;
        fifo_status.total_credits++;
      end
      else if(in_rar_or_other_rd) begin
        in_rar_or_other_rd = 0;
        out = rar_and_other_queue.pop_front();
        data_ref = out.data_in;
        data_marker_ref = out.data_marker;
        reg_marker_ref = out.reg_acc_marker;
        reg_data_marker_ref = out.reg_acc_data_marker;
        comp_marker_ref = out.comp_marker;
        rd_ack_ref = '1;
        fifo_status.total_credits++;
      end
    end
  end


  // Write
  if(can_write) begin
    // Header
    if(!is_data_phase) begin
      if(prev_item.comp_marker)begin
        if(fifo_status.compl_in_fifo) begin
          `uvm_error("FIFO_SBTX_SB", "PROTOCOL ERROR: Two Completion Messages inside FIFO.\n")
        end
        compl_queue.push_back(prev_item);
        fifo_status.compl_in_fifo = 1'b1;
        if(prev_item.data_marker) begin
          in_compl_wr = '1;
          is_data_phase = '1;
        end
      end
      else if(prev_item.req_resp_marker) begin
        if(fifo_status.req_resp_in_fifo >= 2) begin
          `uvm_error("FIFO_SBTX_SB", "PROTOCOL ERROR: More than two Req/Resp Messages inside FIFO.\n")
        end
        req_resp_queue.push_back(prev_item);
        fifo_status.req_resp_in_fifo++;
        fifo_status.total_credits--;
        if(prev_item.data_marker) begin
          in_req_resp_wr = '1;
          is_data_phase = '1;
        end
      end
      else if(prev_item.reg_acc_marker)begin
        rar_and_other_queue.push_back(prev_item);
        fifo_status.total_credits--;
        if(prev_item.data_marker) begin
          in_rar_wr = '1;
          is_data_phase = '1;
        end
      end
      else begin
        rar_and_other_queue.push_back(prev_item);
        fifo_status.total_credits--;
        if(prev_item.data_marker) begin
          in_other_wr = '1;
          is_data_phase = '1;
        end
      end
    end
    // Associated data
    else if(is_data_phase) begin
      is_data_phase = '0;
      if(in_compl_wr) begin
        compl_queue.push_back(prev_item);
        in_compl_wr = 0;
      end
      else if(in_req_resp_wr) begin
        req_resp_queue.push_back(prev_item);
        in_req_resp_wr = 0;
      end
      else if(in_rar_wr | in_other_wr) begin
        rar_and_other_queue.push_back(prev_item);
        in_rar_wr = 0;
        in_other_wr = 0;
      end
    end
  end

  empty_ref = has_data ? (in_compl_rd ? (compl_queue.size() == 0) :
                         (in_req_resp_rd ? (req_resp_queue.size() == 0) :
                                           (rar_and_other_queue.size() == 0)))
                       : (compl_queue.size() == 0 && req_resp_queue.size() == 0 && rar_and_other_queue.size() == 0);

  endfunction

function void check_item();
    // Transaction
    `uvm_info("FIFO_SBTX_SCB", $sformatf("\n\nScoreboard Processing: %s", prev_item.convert2string()), UVM_HIGH)

    // READ (expected outputs)
    if (!item.rst_n || rd_ack_ref || item.rd_ack) begin
      if (item.data_out !== data_ref ||
          item.data_marker_out !== data_marker_ref ||
          item.reg_acc_marker_out !== reg_marker_ref ||
          item.reg_acc_data_marker_out !== reg_data_marker_ref ||
          item.comp_marker_out !== comp_marker_ref ||
          item.rd_ack !== rd_ack_ref) begin
        fail_count++;
        `uvm_error(get_type_name(), $sformatf(
          {"\n[READ MISMATCH]\n",
           "  Expected: data=0x%0h | data_m=%0b | reg_m=%0b | reg_data_m=%0b | comp_m=%0b | rd_ack=%0b\n",
           "  Actual:   data=0x%0h | data_m=%0b | reg_m=%0b | reg_data_m=%0b | comp_m=%0b | rd_ack=%0b\n"},
          data_ref, data_marker_ref, reg_marker_ref, reg_data_marker_ref, comp_marker_ref, rd_ack_ref,
          item.data_out, item.data_marker_out, item.reg_acc_marker_out, item.reg_acc_data_marker_out, item.comp_marker_out, item.rd_ack
        ))
      end else begin
        pass_count++;
        `uvm_info(get_type_name(), $sformatf(
          {"\nREAD MATCH PASSED\n",
          "data=0x%0h | data_m=%0b | reg_m=%0b | reg_data_m=%0b | comp_m=%0b | rd_ack=%0b\n"},
          item.data_out, item.data_marker_out, item.reg_acc_marker_out, item.reg_acc_data_marker_out, item.comp_marker_out, item.rd_ack),
          UVM_HIGH)
      end
    end

    // Empty flag check regardless rd_ack value
    if (item.empty !== empty_ref) begin
      fail_count++;
      `uvm_error(get_type_name(), $sformatf(
        "[EMPTY FLAG MISMATCH] DUT empty=%0b, Ref empty_ref=%0b\n",
        item.empty, empty_ref
      ))
    end

  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("FIFO_SBTX_SB", $sformatf(
      {"\n==================================================\n",
      "             SCOREBOARD SUMMARY REPORT            \n",
      "==================================================\n",
      "  Pass Count  : %0d\n",
      "  Fail Count  : %0d\n",
      "=================================================="},
      pass_count, fail_count
    ), UVM_NONE)
endfunction

endclass

`endif // FIFO_SBTX_SCOREBOARD_SVH