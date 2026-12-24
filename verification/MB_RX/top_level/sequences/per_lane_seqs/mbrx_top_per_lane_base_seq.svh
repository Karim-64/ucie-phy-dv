`ifndef MBRX_TOP_PER_LANE_BASE_SEQ_SVH
`define MBRX_TOP_PER_LANE_BASE_SEQ_SVH

// Top-level base sequence skeleton for per_lane_mbrx_sequencer (MBCLK).
// Owns MB_RX top-level inputs: RD_P (Compare_ip), width_degrade2 (Width_Degrade),
// Width_Degrade_Update_Sync (Width_Degrade_Update).
// Enforces Same-Cycle Reactive UVM Matched-Pair Rule (@(drv_cb) at bottom of mbrx_top_per_lane_sc_driver):
//   start_item -> assign/randomize -> p_sequencer.seqr_aport.write(req) -> finish_item.
class mbrx_top_per_lane_base_seq extends uvm_sequence #(per_lane_mbrx_sequence_item);
  `uvm_object_utils(mbrx_top_per_lane_base_seq)
  `uvm_declare_p_sequencer(per_lane_mbrx_sequencer)

  function new(string name = "mbrx_top_per_lane_base_seq");
    super.new(name);
  endfunction

  // Drive exactly 1 MBCLK cycle (Guardrail #5: 1 seq_item per cycle)
  virtual task drive_item(
    input logic [NUM_LANES-1:0]            rd_p                 = '0,
    input logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade        = All_Lanes,
    input logic                            width_degrade_update = 1'b0
  );
    per_lane_mbrx_sequence_item req;
    req = per_lane_mbrx_sequence_item::type_id::create("req");
    start_item(req);
    req.Compare_ip           = rd_p;
    req.Width_Degrade        = width_degrade;
    req.Width_Degrade_Update = width_degrade_update;
    // Non-owned per_lane_mbrx_if fields left idle (unwired at tb_top)
    req.RST_n                = 1'b1;
    req.LTSM_State           = per_lane_mbrx_pkg::_RESET;
    req.LFSR_Pattern         = '0;
    req.Error_Threshold      = '0;
    req.Comparison_Type      = 1'b0;
    req.Comparison_EN        = 1'b0;
    p_sequencer.seqr_aport.write(req); // BEFORE finish_item (Matched-Pair Rule)
    finish_item(req);                  // returns at end of driven MBCLK cycle
  endtask

  // Guardrail #6: always trail active sequences with idle cycle(s) so active pins don't stay HIGH
  virtual task drive_idle(input int unsigned n = 1, input logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = All_Lanes);
    repeat (n) drive_item(.rd_p('0), .width_degrade(width_degrade), .width_degrade_update(1'b0));
  endtask

  virtual task body();
    // TODO: Implement MB_RX top-level Per-Lane / RD_P stimulus sequences
    drive_idle(1);
  endtask
endclass

`endif // MBRX_TOP_PER_LANE_BASE_SEQ_SVH
