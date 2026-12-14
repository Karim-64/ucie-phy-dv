`ifndef TX_Controller_mon_sequence_item_SVH
`define TX_Controller_mon_sequence_item_SVH

class TX_Controller_mon_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(TX_Controller_mon_sequence_item)

  // -------------------------------------------------------------------------
  // Inputs sampled at the DUT boundary.
  // -------------------------------------------------------------------------
  logic [4:0] Opcode_Synch;
  logic RST_n;
  logic Start_LTSM_Synch;
  logic Done_1;
  logic Done_2;
  logic Done_3;
  logic EMPTY;
  logic EMPTY_2;
  logic [1:0] width_degrade_LTSM_Synch;

  // -------------------------------------------------------------------------
  // DUT outputs sampled by the monitor.
  // -------------------------------------------------------------------------
  logic VALTRAIN_EN;
  logic BYTE_MAP_EN;
  logic PerLaneID_EN;
  logic PN_EN;
  logic Scramble_EN;
  logic [1:0] SEL_1;
  logic SEL_2;
  logic SEL_5;
  logic End_LTSM;
  logic RD_EN;
  logic RD_EN_2;

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "TX_Controller_mon_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("TX_Controller_mon_sequence_item: Opcode_Synch=0x%0h RST_n=%0b Start_LTSM_Synch=%0b Done_1=%0b Done_2=%0b Done_3=%0b EMPTY=%0b EMPTY_2=%0b width_degrade_LTSM_Synch=0x%0h VALTRAIN_EN=%0b BYTE_MAP_EN=%0b PerLaneID_EN=%0b PN_EN=%0b Scramble_EN=%0b SEL_1=0x%0h SEL_2=%0b SEL_5=%0b End_LTSM=%0b RD_EN=%0b RD_EN_2=%0b",
      Opcode_Synch, RST_n, Start_LTSM_Synch, Done_1, Done_2, Done_3, EMPTY, EMPTY_2, width_degrade_LTSM_Synch, VALTRAIN_EN, BYTE_MAP_EN, PerLaneID_EN, PN_EN, Scramble_EN, SEL_1, SEL_2, SEL_5, End_LTSM, RD_EN, RD_EN_2);
  endfunction

endclass

`endif // TX_Controller_mon_sequence_item_SVH
