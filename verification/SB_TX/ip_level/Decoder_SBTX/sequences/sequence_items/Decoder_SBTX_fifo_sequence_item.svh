`ifndef DECODER_SBTX_FIFO_SEQUENCE_ITEM_SVH
`define DECODER_SBTX_FIFO_SEQUENCE_ITEM_SVH

class Decoder_SBTX_fifo_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Decoder_SBTX_fifo_sequence_item)

  // Stimulus fields (driven to the fifo interface)
  rand logic empty_flag;
  rand logic [2*NC-1:0] interface_message;
  rand logic data_marker_out;
  rand logic reg_acc_marker_out;
  rand logic reg_acc_data_marker_out;
  rand logic comp_marker_out;
  rand logic rd_ack;

  // Response fields (sampled from the fifo interface)
  logic rd_en = 1'b0; // initialized to 1'b0 so history updates never read 1'bx before first sample

  // Helper variables & beat-sequencing state
  rand sb_msg_hdr_ph0_s msg_ph0;
  rand sb_msg_hdr_ph1_s msg_ph1;

  rand bit dst_id; // 1 for remote, 0 for local

  rand bit is_data_payload; // 0 = Header Phase, 1 = Data Payload Phase
  static bit prev_is_data     = 1'b0;
  static bit prev_data_marker = 1'b0;

  function new(string name = "Decoder_SBTX_fifo_sequence_item");
    super.new(name);
  endfunction

  // Call from sequence/virtual sequence whenever control interface asserts rst_n == 0
  static function void reset_history();
    prev_is_data     = 1'b0;
    prev_data_marker = 1'b0;
  endfunction

  // -------------------------------------------------------------------------
  // Constraints
  // -------------------------------------------------------------------------
  constraint c_fifo_handshake {
    if (!prev_data_marker) {
      soft empty_flag dist {1'b0 := 7, 1'b1 := 3};
    }
    !rd_en -> (rd_ack == 1'b0);
    soft empty_flag -> (rd_ack == 1'b0);
    soft rd_ack == (!empty_flag && rd_en);
  }

  // Header sections
  constraint c_msg_struct_fields {
    soft msg_ph0.opcode inside {rar_packets, comp_packets, msg_packets};
    soft msg_ph0.srcid  == SRC_ID;

    soft msg_ph1.dstid[1:0] == DST_ID[1:0];
    if (is_data_payload || !(msg_ph0.opcode inside {rar_packets})) {
      soft msg_ph1.dstid[2] == DST_ID[2];
    }
    soft msg_ph1.cp     == 1'b0;
    soft msg_ph1.dp     == 1'b0;
  }

  // Header is sectioned (assumes 2*NC matches {msg_ph1, msg_ph0}); payload is free
  constraint c_interface_message_packing {
    !(is_data_payload) -> (interface_message == {msg_ph1, msg_ph0});
  }

  // 4 output markers (req_resp_marker is internal to FIFO_SBTX, not an output port)
  constraint c_marker_derivation {
    if (is_data_payload == 1'b1) {
      soft {data_marker_out, comp_marker_out, reg_acc_marker_out, reg_acc_data_marker_out} == 4'b0000;
    }
    else if (!empty_flag) {
      soft data_marker_out         == (msg_ph0.opcode inside {data_packets});
      soft reg_acc_marker_out      == (msg_ph0.opcode inside {rar_packets});
      soft reg_acc_data_marker_out == (msg_ph0.opcode inside {SB_MEM_RD_64B, SB_CFG_RD_64B});
      soft comp_marker_out         == (msg_ph0.opcode inside {comp_packets});
    }
  }

  constraint c_data_payload {
    soft is_data_payload dist {1'b0 := 7, 1'b1 := 3};

    // No two consecutive payload words after an acknowledged payload beat
    soft prev_is_data -> (is_data_payload == 1'b0);

    // Header with data_marker_out was acknowledged -> next beat must be its payload
    if (prev_data_marker) {
      soft is_data_payload == 1'b1;
      soft empty_flag      == 1'b0;
    }
  }

  constraint c_dst {
    soft dst_id dist {1'b0 := 50, 1'b1 := 50};
    if (!is_data_payload && (msg_ph0.opcode inside {rar_packets})) {
      msg_ph1.dstid[2] == dst_id; // bit [58] 
    }
  }

  constraint c_local_rar_addr {
    if (!is_data_payload && (msg_ph0.opcode inside {rar_packets}) && (msg_ph1.dstid[2] == 1'b0)) {
      {msg_ph1.msginfo, msg_ph1.msgsubcode} inside {Decoder_SBTX_uirb_sequence_item::VALID_ADDRS};
    }
  }

  // Advance beat state only when a beat is actually acknowledged
  function void post_randomize();
    if (rd_ack) begin
      prev_is_data     = is_data_payload;
      prev_data_marker = (~is_data_payload) & data_marker_out;
    end
  endfunction


  virtual function string convert2string();
    return $sformatf("Decoder_SBTX_fifo_seq_item: rd_en=%0b empty_flag=%0b interface_message=0x%0h data_marker_out=%0b reg_acc_marker_out=%0b reg_acc_data_marker_out=%0b comp_marker_out=%0b rd_ack=%0b",
      rd_en, empty_flag, interface_message, data_marker_out, reg_acc_marker_out, reg_acc_data_marker_out, comp_marker_out, rd_ack);
  endfunction
endclass

`endif // DECODER_SBTX_FIFO_SEQUENCE_ITEM_SVH
