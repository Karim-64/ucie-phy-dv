`ifndef FSM_SBTX_SEQUENCE_ITEM_SVH
`define FSM_SBTX_SEQUENCE_ITEM_SVH

class fsm_sbtx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(fsm_sbtx_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (driven by ctrl driver to DUT & FIFO BFM) - declared rand
  // -------------------------------------------------------------------------
  rand logic       RST_n;
  rand logic [2:0] OPCODE;
  rand logic       Patt_Recev;
  rand logic       Send_Pattern;

  // FIFO BFM write-side stimulus (driven onto fifo_bfm_if)
  rand logic       fifo_wr;
  rand logic       data_marker_in;

  // -------------------------------------------------------------------------
  //  BFM-driven DUT inputs (sampled by monitor) - NOT rand
  // -------------------------------------------------------------------------
  logic Empty_Flag;
  logic Data_Marker_Out;
  logic alarm_64;
  logic alarm_32;
  logic alarm_1ms;
  logic patt_alarm;

  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic Start_1ms;
  logic Ser_En;
  logic Patt_Gen_En;
  logic FIFO_RD;
  logic Patt_Cycle_Done;
  logic Out_Reset_Mess;
  logic Ser_Done;

  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "fsm_sbtx_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("fsm_sbtx_seq_item: RST_n=%0b OPCODE=3'b%03b Patt_Recev=%0b Send_Pattern=%0b fifo_wr=%0b dm_in=%0b | Empty_Flag=%0b Data_Marker_Out=%0b a64=%0b a32=%0b a1ms=%0b p_alm=%0b | Start_1ms=%0b Ser_En=%0b Patt_Gen_En=%0b FIFO_RD=%0b Patt_Cycle_Done=%0b Out_Reset_Mess=%0b Ser_Done=%0b",
      RST_n, OPCODE, Patt_Recev, Send_Pattern, fifo_wr, data_marker_in,
      Empty_Flag, Data_Marker_Out, alarm_64, alarm_32, alarm_1ms, patt_alarm,
      Start_1ms, Ser_En, Patt_Gen_En, FIFO_RD, Patt_Cycle_Done, Out_Reset_Mess, Ser_Done);
  endfunction

endclass

`endif // FSM_SBTX_SEQUENCE_ITEM_SVH
