`ifndef FIFO_SBTX_SEQUENCE_ITEM_SVH
`define FIFO_SBTX_SEQUENCE_ITEM_SVH

class FIFO_SBTX_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(FIFO_SBTX_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic rst_n;
  rand logic wr_en;
  rand logic rd_en;
  rand logic [FIFO_WIDTH-1:0] data_in;
  rand logic data_marker;
  rand logic reg_acc_marker;
  rand logic reg_acc_data_marker;
  rand logic comp_marker;
  rand logic req_resp_marker;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [FIFO_WIDTH-1:0] data_out;
  logic data_marker_out;
  logic reg_acc_marker_out;
  logic reg_acc_data_marker_out;
  logic comp_marker_out;
  logic empty;
  logic rd_ack;

  // helper variables
  rand sb_msg_hdr_ph0_s  msg_ph0;
  rand sb_msg_hdr_ph1_s  msg_ph1;

  rand bit is_data_payload; // 0 = Header Phase, 1 = Data Payload Phase
  static bit prev_is_data;
  static bit prev_data_marker;
  static bit [2:0] prev_comp_wr = '0;
  static bit [2:0] prev_req_resp_wr = '0;
  static bit [2:0] prev_credit_wr = '0;

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "FIFO_SBTX_sequence_item");
    super.new(name);
  endfunction
  
  // -------------------------------------------------------------------------
  //  Constraints
  // -------------------------------------------------------------------------
  constraint c_rst_n {
    rst_n dist {0:=1, 1:=9};
  }

  constraint c_en {
    wr_en dist {1:=7, 0:=3};
    rd_en dist {1:=7, 0:=3};
  }

  // Header sections
  constraint c_msg_struct_fields {
    // Access header phase 0 fields
    msg_ph0.opcode  inside {rar_packets, comp_packets, msg_packets};
    msg_ph0.srcid   inside {SRC_ID, 3'b001} ; // Default PHY Source ID

    // Access header phase 1 fields
    msg_ph1.dstid   == DST_ID; // Default PHY Dest ID
    msg_ph1.cp      == 1'b0;   // Control parity
    msg_ph1.dp      == 1'b0;   // Data parity
  }

  // Header is sectioned while data is freely randomized
  constraint c_data_in_packing {
    !(is_data_payload) -> data_in == {msg_ph1, msg_ph0};
  }

  constraint c_marker_derivation {
    // data payload has all markers deasserted
    if (is_data_payload == 1'b1) {
      {data_marker, comp_marker, reg_acc_marker, reg_acc_data_marker, req_resp_marker} == 5'b00000;
    }
    // header markers according to message types
    else {
      data_marker         == (msg_ph0.opcode inside {data_packets});
      reg_acc_marker      == (msg_ph0.opcode inside {rar_packets});
      reg_acc_data_marker == (msg_ph0.opcode inside {SB_MEM_RD_64B, SB_CFG_RD_64B});
      comp_marker         == (msg_ph0.opcode inside {comp_packets});
      req_resp_marker     == (msg_ph0.opcode == SB_MSG_NO_DATA && msg_ph0.msgcode inside {req_resp_msgcodes});
    }
  }

  constraint c_fifo_status {
    (fifo_status.compl_in_fifo || (|prev_comp_wr)) -> comp_marker == 0;
    ((fifo_status.req_resp_in_fifo + int'(prev_req_resp_wr[0]) + int'(prev_req_resp_wr[1]) + int'(prev_req_resp_wr[2])) >= 2) -> req_resp_marker == 0;
    ((fifo_status.total_credits - (int'(prev_credit_wr[0]) + int'(prev_credit_wr[1]) + int'(prev_credit_wr[2]))) <= 0 && !prev_data_marker) -> (!comp_marker -> wr_en == 0);
  }

  constraint c_data_payload {
    // more headers than data
    is_data_payload dist {0:=7, 1:=3};

    // no two consecutive data words
    (prev_is_data) -> (is_data_payload == 0);

    // prev wr_en was asserted, prev header with data, next cycle is data
    if(prev_data_marker){
      is_data_payload == 1'b1;
      wr_en == 1;
    } 
  }

  // prev flags reset on rst_n deassertion
  // if prev word is header with data_marker asserted, next word is data
  // if wr_en is not asserted, a header with data doesn't count and the next word is not data 
  function void post_randomize();
    if(~rst_n) begin
      prev_is_data = '0;
      prev_data_marker = '0;
      prev_comp_wr = '0;
      prev_req_resp_wr = '0;
      prev_credit_wr = '0;
    end
    else begin
      prev_is_data = is_data_payload;
      prev_data_marker = ~(is_data_payload) & data_marker & wr_en;
      prev_comp_wr = {prev_comp_wr[1:0], (~(is_data_payload) & comp_marker & wr_en)};
      prev_req_resp_wr = {prev_req_resp_wr[1:0], (~(is_data_payload) & req_resp_marker & wr_en)};
      prev_credit_wr = {prev_credit_wr[1:0], (~(is_data_payload) & ~comp_marker & wr_en)};
    end
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  // virtual function string convert2string();
  //   return $sformatf("FIFO_SBTX_seq_item: rst_n=%0b wr_en=%0b rd_en=%0b data_in=0x%0h data_marker=%0b reg_acc_marker=%0b reg_acc_data_marker=%0b comp_marker=%0b req_resp_marker=%0b data_out=0x%0h data_marker_out=%0b reg_acc_marker_out=%0b reg_acc_data_marker_out=%0b comp_marker_out=%0b empty=%0b rd_ack=%0b",
  //     rst_n, wr_en, rd_en, data_in, data_marker, reg_acc_marker, reg_acc_data_marker, comp_marker, req_resp_marker, data_out, data_marker_out, reg_acc_marker_out, reg_acc_data_marker_out, comp_marker_out, empty, rd_ack);
  // endfunction
  
  // WITHOUT OUTPUTS
  virtual function string convert2string();
    return $sformatf("FIFO_SBTX_seq_item: rst_n=%0b wr_en=%0b rd_en=%0b data_in=0x%0h data_marker=%0b reg_acc_marker=%0b reg_acc_data_marker=%0b comp_marker=%0b req_resp_marker=%0b",
      rst_n, wr_en, rd_en, data_in, data_marker, reg_acc_marker, reg_acc_data_marker, comp_marker, req_resp_marker);
  endfunction

endclass

`endif // FIFO_SBTX_SEQUENCE_ITEM_SVH
