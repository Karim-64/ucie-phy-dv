`ifndef ALL_LANES_DESERIALIZERS_MBRX_SEQUENCE_ITEM_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_SEQUENCE_ITEM_SVH

class all_lanes_deserializers_mbrx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(all_lanes_deserializers_mbrx_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic RST_n;
  rand logic Deserializer_EN1;
  rand logic Deserializer_EN2;
  rand logic [NUM_LANES-1:0] Data_Lanes;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [W_D_SIZE-1:0] All_Lanes;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "all_lanes_deserializers_mbrx_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("all_lanes_deserializers_mbrx_seq_item: RST_n=%0b Deserializer_EN1=%0b Deserializer_EN2=%0b Data_Lanes=0x%0h All_Lanes=0x%0h",
      RST_n, Deserializer_EN1, Deserializer_EN2, Data_Lanes, All_Lanes);
  endfunction

endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_SEQUENCE_ITEM_SVH
