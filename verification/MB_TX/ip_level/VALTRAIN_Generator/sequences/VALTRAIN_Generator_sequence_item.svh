`ifndef VALTRAIN_GENERATOR_SEQUENCE_ITEM_SVH
`define VALTRAIN_GENERATOR_SEQUENCE_ITEM_SVH

class VALTRAIN_Generator_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(VALTRAIN_Generator_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic VALTRAIN_EN;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [7:0] Valid;
  logic VLD_SER_EN;
  logic Done_1;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "VALTRAIN_Generator_sequence_item");
    super.new(name);
  endfunction

  //constraints
int counter;

constraint active_c {
  if (counter == 1024)
    VALTRAIN_EN == 1'b0;
  else
    VALTRAIN_EN == 1'b1;
}

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("VALTRAIN_Generator_seq_item: VALTRAIN_EN=%0b Valid=0x%0h VLD_SER_EN=%0b Done_1=%0b",
      VALTRAIN_EN, Valid, VLD_SER_EN, Done_1);
  endfunction

endclass

`endif // VALTRAIN_GENERATOR_SEQUENCE_ITEM_SVH
