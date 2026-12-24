`ifndef PER_LANE_MBRX_SEQUENCE_ITEM_SVH
`define PER_LANE_MBRX_SEQUENCE_ITEM_SVH

class per_lane_mbrx_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(per_lane_mbrx_sequence_item)

  // -------------------------------------------------------------------------
  //  Stimulus fields (directly driven to the DUT) - declared rand
  // -------------------------------------------------------------------------
  rand logic RST_n;
  rand logic Width_Degrade_Update;
  rand logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade;
  rand LTSM_states LTSM_State;
  rand logic [Pattern_Length-1:0] Lanes_IDs [NUM_LANES-1:0];
  rand logic [NUM_LANES-1:0] LFSR_Pattern;
  rand logic [NUM_LANES-1:0] Compare_ip;
  rand logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold;
  rand logic Comparison_Type;
  rand logic Comparison_EN;
  // -------------------------------------------------------------------------
  //  Response fields (sampled from the DUT) - NOT rand
  // -------------------------------------------------------------------------
  logic Comparison_Done;
  logic [NUM_LANES-1:0] Faulty_Lanes;
  // -------------------------------------------------------------------------
  //  Constructor
  // -------------------------------------------------------------------------
  function new(string name = "per_lane_mbrx_sequence_item");
    super.new(name);
  endfunction

  // -------------------------------------------------------------------------
  //  convert2string - human-readable representation for logs / debug
  // -------------------------------------------------------------------------
  virtual function string convert2string();
    return $sformatf("per_lane_mbrx_seq_item: RST_n=%0b Width_Degrade_Update=%0b Width_Degrade=0x%0h LTSM_State=%s Lanes_IDs=%p LFSR_Pattern=0x%0h Compare_ip=0x%0h Error_Threshold=0x%0h Comparison_Type=%0b Comparison_EN=%0b Comparison_Done=%0b Faulty_Lanes=0x%0h",
      RST_n, Width_Degrade_Update, Width_Degrade, LTSM_State.name(), Lanes_IDs, LFSR_Pattern, Compare_ip, Error_Threshold, Comparison_Type, Comparison_EN, Comparison_Done, Faulty_Lanes);
  endfunction

endclass

`endif // PER_LANE_MBRX_SEQUENCE_ITEM_SVH
