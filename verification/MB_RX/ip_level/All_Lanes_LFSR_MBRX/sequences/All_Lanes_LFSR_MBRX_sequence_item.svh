`ifndef ALL_LANES_LFSR_MBRX_SEQUENCE_ITEM_SVH
`define ALL_LANES_LFSR_MBRX_SEQUENCE_ITEM_SVH

class All_Lanes_LFSR_MBRX_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(All_Lanes_LFSR_MBRX_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic                 RST_n;
  rand LTSM_states           Opcode_Synch;
  rand logic                 EN;
  rand logic [NUM_LANES-1:0] Data_In;
  rand logic                 SEL_3;

  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic [NUM_LANES-1:0] Data_Out;

  // Soft distribution favoring corner patterns alongside uniform random data
  constraint c_data_in_dist {
    soft Data_In dist {
      16'h0000                  := 5,
      16'hFFFF                  := 5,
      16'h5555                  := 5,
      16'hAAAA                  := 5,
      [16'h0001 : 16'h5554]     := 25,
      [16'h5556 : 16'hAAA9]     := 25,
      [16'hAAAB : 16'hFFFE]     := 30
    };
  }

  function new(string name = "All_Lanes_LFSR_MBRX_sequence_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("All_Lanes_LFSR_MBRX_seq_item: RST_n=%0b Opcode_Synch=%s(0x%0h) EN=%0b Data_In=0x%0h SEL_3=%0b Data_Out=0x%0h",
      RST_n, Opcode_Synch.name(), Opcode_Synch, EN, Data_In, SEL_3, Data_Out);
  endfunction

endclass

`endif // ALL_LANES_LFSR_MBRX_SEQUENCE_ITEM_SVH
