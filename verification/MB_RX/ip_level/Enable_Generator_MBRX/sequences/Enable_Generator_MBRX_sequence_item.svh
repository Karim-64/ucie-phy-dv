`ifndef ENABLE_GENERATOR_MBRX_SEQUENCE_ITEM_SVH
`define ENABLE_GENERATOR_MBRX_SEQUENCE_ITEM_SVH

class Enable_Generator_MBRX_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(Enable_Generator_MBRX_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic RST_n;
  rand logic [4:0] LTSM_State;
  rand logic [2:0] Width_Degrade;
  rand logic Width_Degrade_Update;
  rand logic Valid;
  rand logic Comparison_Done;
  rand logic Valid_Frame_Error;
  rand logic Detec_succ;
  rand logic Test_Resp;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic Vchk_EN;
  logic Descr_EN;
  logic Deserializer_EN1;
  logic Deserializer_EN2;
  logic Data_Comparator_EN;
  logic Valid_Detected;
  logic Comparison_Type;
  logic LFSR_SEL;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "Enable_Generator_MBRX_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("Enable_Generator_MBRX_seq_item: RST_n=%0b LTSM_State=0x%0h Width_Degrade=0x%0h Width_Degrade_Update=%0b Valid=%0b Comparison_Done=%0b Valid_Frame_Error=%0b Detec_succ=%0b Test_Resp=%0b Vchk_EN=%0b Descr_EN=%0b Deserializer_EN1=%0b Deserializer_EN2=%0b Data_Comparator_EN=%0b Valid_Detected=%0b Comparison_Type=%0b LFSR_SEL=%0b",
      RST_n, LTSM_State, Width_Degrade, Width_Degrade_Update, Valid, Comparison_Done, Valid_Frame_Error, Detec_succ, Test_Resp, Vchk_EN, Descr_EN, Deserializer_EN1, Deserializer_EN2, Data_Comparator_EN, Valid_Detected, Comparison_Type, LFSR_SEL);
  endfunction

endclass

`endif // ENABLE_GENERATOR_MBRX_SEQUENCE_ITEM_SVH
