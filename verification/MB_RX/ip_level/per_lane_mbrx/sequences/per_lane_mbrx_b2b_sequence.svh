`ifndef PER_LANE_MBRX_B2B_SEQUENCE_SVH
`define PER_LANE_MBRX_B2B_SEQUENCE_SVH

class per_lane_mbrx_b2b_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_b2b_sequence)

  logic [NUM_LANES-1:0]              lfsr_data      [Iteration_Count_LFSR];
  logic [NUM_LANES-1:0]              comp_data_lfsr [Iteration_Count_LFSR];
  logic [Pattern_Length-1:0]         lane_ids_data  [NUM_LANES-1:0];
  logic [NUM_LANES-1:0]              comp_data_id   [Iteration_Count_Lane_ID * Pattern_Length];
  logic [ERROR_THRESHOLD_LENGTH-1:0] cfg_threshold = 16'd10;

  function new(string name = "per_lane_mbrx_b2b_sequence");
    super.new(name);
  endfunction

  // Run back-to-back windows (Comparison_EN held continuously HIGH between tests)
  // for a given Width_Degrade setting:
  //   1. LFSR Fail (errors > threshold)          -> B2B ->
  //   2. LFSR Pass (errors == 0)                 -> B2B ->
  //   3. LFSR Pass (errors == threshold)         -> B2B ->
  //   4. Per-Lane ID Pass (16 clean at [0..15])  -> B2B ->
  //   5. Per-Lane ID Fail (15 clean at [0..14])  -> B2B ->
  //   6. Per-Lane ID Pass (16 clean at [112..127]) -> B2B ->
  //   7. LFSR Pass (errors == 0)                 -> deassert Comparison_EN
  virtual task run_b2b_for_width(logic [WIDTH_DEGRADE_LENGTH-1:0] wd);
    set_width_degrade(wd);

    // 1. LFSR -> FAIL (errors > threshold)
    prepare_lfsr_data(cfg_threshold + 5, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold, 1'b0);

    // 2. B2B LFSR -> PASS (0 errors; verifies Error_Bits_LFSR cleared)
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold, 1'b0);

    // 3. B2B LFSR -> PASS (errors == threshold)
    prepare_lfsr_data(cfg_threshold, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold, 1'b0);

    // 4. B2B Mode Switch (LFSR -> Per-Lane ID) -> PASS (16 clean frames at start)
    prepare_lane_id_data(Suff_Frames, 0, lane_ids_data, comp_data_id);
    send_lane_id_pattern(lane_ids_data, comp_data_id, 1'b0);

    // 5. B2B Per-Lane ID -> FAIL (15 clean frames; verifies Cons_Counter cleared)
    prepare_lane_id_data(Suff_Frames - 1, 0, lane_ids_data, comp_data_id);
    send_lane_id_pattern(lane_ids_data, comp_data_id, 1'b0);

    // 6. B2B Per-Lane ID -> PASS (16 clean frames at end [112..127])
    prepare_lane_id_data(Suff_Frames, Iteration_Count_Lane_ID - Suff_Frames, lane_ids_data, comp_data_id);
    send_lane_id_pattern(lane_ids_data, comp_data_id, 1'b0);

    // 7. B2B Mode Switch (Per-Lane ID -> LFSR) -> PASS (0 errors), then deassert EN
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold, 1'b1);
  endtask

  virtual task body();
    foreach (valid_widths[w]) begin
      run_b2b_for_width(valid_widths[w]);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_B2B_SEQUENCE_SVH
