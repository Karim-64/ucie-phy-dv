`ifndef TOGGLE_SYNCHRONIZER_SLOW_SEQUENCE_ITEM_SVH
`define TOGGLE_SYNCHRONIZER_SLOW_SEQUENCE_ITEM_SVH

class toggle_synchronizer_slow_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(toggle_synchronizer_slow_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic s_rst_n;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic event_out;
  // -------------------------------------------------------------------------
  //  Constraints
  // -------------------------------------------------------------------------

  constraint c_s_rst_n {
    s_rst_n dist { 1'b0 := 5, 1'b1 := 95 };
  }

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "toggle_synchronizer_slow_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("toggle_synchronizer_slow_seq_item: s_rst_n=%0b event_out=%0b",
      s_rst_n, event_out);
  endfunction

endclass

`endif // TOGGLE_SYNCHRONIZER_SLOW_SEQUENCE_ITEM_SVH
