`ifndef BYTE_MAPPER_SEQUENCE_ITEM_SVH
`define BYTE_MAPPER_SEQUENCE_ITEM_SVH

class Byte_Mapper_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Byte_Mapper_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic BYTE_MAP_EN;
  rand logic [1:0] width_degrade_LTSM_Synch;
  rand logic [63:0][7:0] lp_data_Synch;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [7:0] Lanes [15:0];
  logic [7:0] Valid;
  logic VLD_SER_EN;
  logic LANE_SER_EN;
  logic Done_2;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "Byte_Mapper_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    string str;
    str = $sformatf("time: %0t\nByte_Mapper_seq_item: BYTE_MAP_EN=%0b width_degrade_LTSM_Synch=0x%0h lp_data_Synch=0x%0h Valid=0x%0h VLD_SER_EN=%0b LANE_SER_EN=%0b Done_2=%0b",
      $time, BYTE_MAP_EN, width_degrade_LTSM_Synch, lp_data_Synch, Valid, VLD_SER_EN, LANE_SER_EN, Done_2);
    // Unpacked arrays cannot be passed to $sformatf directly: print element by element.
    foreach (Lanes[i])
      str = {str, $sformatf(" Lanes[%0d]=0x%0h", i, Lanes[i])};
    return str;
  endfunction

  // -------------------------------------------------------------------------
  //  do_copy - copies every field from another item (used by copy() / clone())
  // -------------------------------------------------------------------------
  virtual function void do_copy(uvm_object rhs);
    Byte_Mapper_sequence_item rhs_;

    if (!$cast(rhs_, rhs))
      `uvm_fatal("DO_COPY", "rhs is not a Byte_Mapper_sequence_item")

    super.do_copy(rhs);

    // Stimulus fields
    BYTE_MAP_EN              = rhs_.BYTE_MAP_EN;
    width_degrade_LTSM_Synch = rhs_.width_degrade_LTSM_Synch;
    lp_data_Synch            = rhs_.lp_data_Synch;

    // Response fields
    foreach (Lanes[i])
      Lanes[i] = rhs_.Lanes[i];
    Valid       = rhs_.Valid;
    VLD_SER_EN  = rhs_.VLD_SER_EN;
    LANE_SER_EN = rhs_.LANE_SER_EN;
    Done_2      = rhs_.Done_2;
  endfunction

endclass

`endif // BYTE_MAPPER_SEQUENCE_ITEM_SVH
