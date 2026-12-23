`ifndef DECODER_SBTX_PE_SEQUENCE_ITEM_SVH
`define DECODER_SBTX_PE_SEQUENCE_ITEM_SVH

class Decoder_SBTX_pe_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Decoder_SBTX_pe_sequence_item)

  // Stimulus fields (driven to the pe interface)
  rand logic d2d_resend_req;

  // Response fields (sampled from the pe interface) - NOT rand
  // Initialized to 1'b0 so history updates never read 1'bx before first sample
  logic data_marker = 1'b0;
  logic comp_marker = 1'b0;
  logic d2d_en      = 1'b0;

  // Tracks whether the previous beat was a header carrying a data payload
  static bit prev_hdr_with_data = 1'b0;

  function new(string name = "Decoder_SBTX_pe_sequence_item");
    super.new(name);
  endfunction

  // Called from sequence/virtual sequence whenever control interface asserts rst_n == 0
  static function void reset_history();
    prev_hdr_with_data = 1'b0;
  endfunction

  // -------------------------------------------------------------------------
  // Constraints
  // -------------------------------------------------------------------------
  // Block d2d_resend_req whenever d2d_en is deasserted (hard constraint),
  // and softly block between a header-with-data beat and its data beat.
  constraint c_resend_req {
    soft prev_hdr_with_data -> (d2d_resend_req == 1'b0);
    (!d2d_en) -> (d2d_resend_req == 1'b0);
  }

  function void post_randomize();
    prev_hdr_with_data = (d2d_en === 1'b1) && (data_marker === 1'b1);
  endfunction

  virtual function string convert2string();
    return $sformatf("Decoder_SBTX_pe_seq_item: data_marker=%0b comp_marker=%0b d2d_en=%0b d2d_resend_req=%0b",
      data_marker, comp_marker, d2d_en, d2d_resend_req);
  endfunction
endclass

`endif // DECODER_SBTX_PE_SEQUENCE_ITEM_SVH