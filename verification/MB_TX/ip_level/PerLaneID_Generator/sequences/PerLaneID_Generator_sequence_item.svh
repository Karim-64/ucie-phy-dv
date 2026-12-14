`ifndef PERLANEID_GENERATOR_SEQUENCE_ITEM_SVH
`define PERLANEID_GENERATOR_SEQUENCE_ITEM_SVH

class PerLaneID_Generator_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(PerLaneID_Generator_sequence_item)

// DUT Inputs
  rand logic       PerLaneID_EN;
  rand logic [1:0] width_degrade_LTSM_Synch;

  // DUT Outputs
  logic [7:0] Lanes [15:0];
  logic [7:0] Valid;
  logic       VLD_SER_EN;
  logic       LANE_SER_EN;
  logic       Done_3;

  function new(string name = "PerLaneID_Generator_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("PerLaneID_Generator_seq_item: PerLaneID_EN=%0b width_degrade_LTSM_Synch=0x%0h Lanes=%p Valid=0x%0h VLD_SER_EN=%0b LANE_SER_EN=%0b Done_3=%0b",
      PerLaneID_EN, width_degrade_LTSM_Synch, Lanes, Valid, VLD_SER_EN, LANE_SER_EN, Done_3);
  endfunction

endclass

`endif // PERLANEID_GENERATOR_SEQUENCE_ITEM_SVH
