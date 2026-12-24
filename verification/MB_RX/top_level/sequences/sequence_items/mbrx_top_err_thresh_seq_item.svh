`ifndef MBRX_TOP_ERR_THRESH_SEQ_ITEM_SVH
`define MBRX_TOP_ERR_THRESH_SEQ_ITEM_SVH

class mbrx_top_err_thresh_seq_item extends uvm_sequence_item;
  `uvm_object_utils(mbrx_top_err_thresh_seq_item)

  // Driven input (LCLK)
  rand logic [Universal_pkg::ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold;

  // Monitored output (LCLK, post top-level ~ inversion: 1 = functional)
  logic [Universal_pkg::NUM_LANES-1:0] faulty_lanes;

  function new(string name = "mbrx_top_err_thresh_seq_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("Error_Threshold=0x%04h faulty_lanes=0x%04h", Error_Threshold, faulty_lanes);
  endfunction
endclass

`endif // MBRX_TOP_ERR_THRESH_SEQ_ITEM_SVH
