`ifndef TX_Controller_driver_sequence_item_SVH
`define TX_Controller_driver_sequence_item_SVH

class TX_Controller_driver_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(TX_Controller_driver_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic [4:0] Opcode_Synch;
  rand logic RST_n;
  rand logic Start_LTSM_Synch;
  rand logic EMPTY;
  rand logic EMPTY_2;
  rand logic [1:0] width_degrade_LTSM_Synch;


  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "TX_Controller_driver_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("TX_Controller_driver_sequence_item: Opcode_Synch=0x%0h RST_n=%0b Start_LTSM_Synch=%0b EMPTY=%0b EMPTY_2=%0b width_degrade_LTSM_Synch=0x%0h",
      Opcode_Synch, RST_n, Start_LTSM_Synch, EMPTY, EMPTY_2, width_degrade_LTSM_Synch);
  endfunction

endclass

`endif // TX_Controller_driver_sequence_item_SVH
