`ifndef PER_LANE_MBRX_LANE_ID_SEQUENCE_SVH
`define PER_LANE_MBRX_LANE_ID_SEQUENCE_SVH

class per_lane_mbrx_lane_id_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_lane_id_sequence)

  // Configuration variables
  bit                              test_all_widths   = 1'b1;
  logic [WIDTH_DEGRADE_LENGTH-1:0] cfg_width_degrade = All_Lanes;

  // Data buffers for the 2048-cycle Per-Lane ID comparison window
  logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0];
  logic [NUM_LANES-1:0]      comp_data [Iteration_Count_Lane_ID * Pattern_Length];

  function new(string name = "per_lane_mbrx_lane_id_sequence");
    super.new(name);
  endfunction

  // Run basic Per-Lane ID scenarios for a given Width_Degrade setting:
  // 1. 0 errors (all 128 frames clean)                       -> PASS
  // 2. Exact 16 consecutive clean frames at start [0..15]    -> PASS
  // 3. Exact 16 consecutive clean frames at end   [112..127] -> PASS
  // 4. More than 16 consecutive clean frames      (20 > 16)  -> PASS
  // 5. Fewer than 16 consecutive clean frames     (15 < 16)  -> FAIL
  virtual task run_lane_id_for_width(logic [WIDTH_DEGRADE_LENGTH-1:0] wd);
    int unsigned streak_lengths [5] = '{Iteration_Count_Lane_ID, Suff_Frames, Suff_Frames, Suff_Frames + 4, Suff_Frames - 1};
    int unsigned start_iters    [5] = '{0,                       0,           Iteration_Count_Lane_ID - Suff_Frames, 20, 0};

    set_width_degrade(wd);

    foreach (streak_lengths[i]) begin
      prepare_lane_id_data(streak_lengths[i], start_iters[i], lane_ids_data, comp_data);
      send_lane_id_pattern(lane_ids_data, comp_data);
    end
  endtask

  virtual task body();
    if (test_all_widths) begin
      foreach (valid_widths[w]) begin
        run_lane_id_for_width(valid_widths[w]);
      end
    end else begin
      run_lane_id_for_width(cfg_width_degrade);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_LANE_ID_SEQUENCE_SVH
