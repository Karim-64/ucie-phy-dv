`ifndef MBRX_TOP_OUT_SEQ_ITEM_SVH
`define MBRX_TOP_OUT_SEQ_ITEM_SVH

// Full-snapshot LCLK OUTPUT item emitted by mbrx_top_out_tlm_assembler whenever
// ANY output flag is asserted. Always carries ALL top-level LCLK outputs so
// mbrx_top_scoreboard catches any flag spuriously asserted in an unrelated state.
class mbrx_top_out_seq_item extends uvm_sequence_item;
  `uvm_object_utils(mbrx_top_out_seq_item)

  // From Demapper_MBRX_LCLK_monitor (LCLK)
  logic [63:0][7:0]     pl_data           = '0;
  logic                 pl_valid          = 1'b0;
  logic                 pl_error          = 1'b0;
  logic                 mb_rx_done        = 1'b0;

  // From Top-Level Sync Reactive Monitors (LCLK)
  logic                 valid_frame_error = 1'b0;
  logic                 detec_succ        = 1'b0;
  logic                 Comparison_Done   = 1'b0;

  // From err_thresh_faulty_agent monitor (LCLK, post ~ inversion)
  logic [NUM_LANES-1:0] faulty_lanes      = '0;

  function new(string name = "mbrx_top_out_seq_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("pl_valid=%0b pl_error=%0b mb_rx_done=%0b detec_succ=%0b vfe=%0b cmp_done=%0b faulty=16'h%04h pl_data[63:60]=%02h_%02h_%02h_%02h..[3:0]=%02h_%02h_%02h_%02h",
                     pl_valid, pl_error, mb_rx_done,
                     detec_succ, valid_frame_error, Comparison_Done, faulty_lanes,
                     pl_data[63], pl_data[62], pl_data[61], pl_data[60],
                     pl_data[3],  pl_data[2],  pl_data[1],  pl_data[0]);
  endfunction
endclass

`endif // MBRX_TOP_OUT_SEQ_ITEM_SVH
