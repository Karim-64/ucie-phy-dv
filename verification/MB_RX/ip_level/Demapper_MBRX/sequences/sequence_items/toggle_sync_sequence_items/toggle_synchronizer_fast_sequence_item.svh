`ifndef TOGGLE_SYNCHRONIZER_FAST_SEQUENCE_ITEM_SVH
`define TOGGLE_SYNCHRONIZER_FAST_SEQUENCE_ITEM_SVH

class toggle_synchronizer_fast_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(toggle_synchronizer_fast_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic f_rst_n;
  rand logic event_in;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------

  // -------------------------------------------------------------------------
  //  Constraints
  // -------------------------------------------------------------------------

  constraint c_f_rst_n {
    f_rst_n dist { 1'b0 := 5, 1'b1 := 95 };
  }

  constraint c_event_in {
    event_in dist { 1'b0 := 50, 1'b1 := 50 };
  }
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "toggle_synchronizer_fast_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("toggle_synchronizer_fast_seq_item: f_rst_n=%0b event_in=%0b",
      f_rst_n, event_in);
  endfunction

endclass

`endif // TOGGLE_SYNCHRONIZER_FAST_SEQUENCE_ITEM_SVH
