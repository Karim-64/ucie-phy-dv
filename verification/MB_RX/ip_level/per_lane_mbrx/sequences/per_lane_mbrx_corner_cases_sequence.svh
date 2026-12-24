`ifndef PER_LANE_MBRX_CORNER_CASES_SEQUENCE_SVH
`define PER_LANE_MBRX_CORNER_CASES_SEQUENCE_SVH

class per_lane_mbrx_corner_cases_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_corner_cases_sequence)

  logic [NUM_LANES-1:0]      lfsr_data     [Iteration_Count_LFSR];
  logic [NUM_LANES-1:0]      comp_data_lfsr[Iteration_Count_LFSR];
  logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0];
  logic [NUM_LANES-1:0]      comp_data_id  [Iteration_Count_Lane_ID * Pattern_Length];

  logic [ERROR_THRESHOLD_LENGTH-1:0] cfg_threshold = 16'd10;
  logic [WIDTH_DEGRADE_LENGTH-1:0]   invalid_widths [5] = '{3'b000, 3'b100, 3'b101, 3'b110, 3'b111};

  function new(string name = "per_lane_mbrx_corner_cases_sequence");
    super.new(name);
  endfunction

  virtual task body();
    set_width_degrade(All_Lanes);

    // =========================================================================
    // 1. Completely Inverted Lane Case (4096 errors -> Fail, no counter rollover)
    // =========================================================================
    prepare_lfsr_data(Iteration_Count_LFSR, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold);

    // =========================================================================
    // 2. Bit-Shifted Pattern in Per-Lane ID Mode (offset by 4 cycles -> Fail)
    // =========================================================================
    prepare_lane_id_bit_shifted_data(4, lane_ids_data, comp_data_id);
    send_lane_id_pattern(lane_ids_data, comp_data_id);

    // =========================================================================
    // 3. Insert LTSM_State == _RESET midway, then start a new test
    // =========================================================================
    // Run 500 cycles of LFSR with heavy errors (500 errors > threshold)
    prepare_lfsr_data(500, lfsr_data, comp_data_lfsr);
    send_lfsr_partial(500, lfsr_data, comp_data_lfsr, cfg_threshold);

    // Assert LTSM_State == _RESET mid-test while Comparison_EN == 1 (must act as full reset)
    `uvm_do_with(req, {
      RST_n                == 1'b1;
      LTSM_State           == _RESET;
      Width_Degrade_Update == 1'b0;
      Comparison_EN        == 1'b1;
    })
    p_sequencer.seqr_aport.write(req);

    // Start a fresh 4096-cycle clean LFSR test
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold);

    // =========================================================================
    // 4. Insert RST_n == 0 midway, then start a new test
    // =========================================================================
    // Run 500 cycles of LFSR with heavy errors, then assert RST_n == 0 mid-test
    prepare_lfsr_data(500, lfsr_data, comp_data_lfsr);
    send_lfsr_partial(500, lfsr_data, comp_data_lfsr, cfg_threshold);
    apply_reset(2);

    // Immediately launch a clean 4096-cycle LFSR test
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold);

    // =========================================================================
    // 5. Drop Comparison_EN = 0 mid-window (including boundary cycles 2047 & 4095),
    //    then immediately launch a clean test after 1 idle cycle (0 state leakage)
    // =========================================================================
    // 5a. Per-Lane ID boundary abort at cycle 2047 (1 cycle before 2048 completion)
    prepare_lane_id_data(0, 0, lane_ids_data, comp_data_id); // All frames faulty
    send_lane_id_partial(Iteration_Count_Lane_ID * Pattern_Length - 1, lane_ids_data, comp_data_id); // 2047 cycles
    deassert_comparison_en(1); // 1 idle cycle (Comparison_Done must remain 0, Faulty_Lanes == 16'h0000)

    // Immediately launch a clean 2048-cycle Per-Lane ID test (16 clean frames -> PASS)
    prepare_lane_id_data(Suff_Frames, 0, lane_ids_data, comp_data_id);
    send_lane_id_pattern(lane_ids_data, comp_data_id);

    // 5b. LFSR boundary abort at cycle 4095 (1 cycle before 4096 completion)
    prepare_lfsr_data(Iteration_Count_LFSR, lfsr_data, comp_data_lfsr); // All bits faulty
    send_lfsr_partial(Iteration_Count_LFSR - 1, lfsr_data, comp_data_lfsr, cfg_threshold); // 4095 cycles
    deassert_comparison_en(1); // 1 idle cycle (Comparison_Done must remain 0, Faulty_Lanes == 16'h0000)

    // Immediately launch a clean 4096-cycle LFSR test (0 errors -> PASS)
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold);

    // =========================================================================
    // 6. Assert Width_Degrade_Update mid-test (must be ignored)
    // =========================================================================
    // Configure Least_Sig_Lanes (3'b001) while idle
    set_width_degrade(Least_Sig_Lanes);

    // Run 0-error LFSR test and attempt to switch to Most_Sig_Lanes (3'b010) at cycle 500
    // Update must be ignored -> output at cycle 4096 must still reflect Least_Sig_Lanes (16'hFF00)
    prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
    send_lfsr_with_mid_width_update(lfsr_data, comp_data_lfsr, cfg_threshold, 500, Most_Sig_Lanes);

    // =========================================================================
    // 7. Invalid / Unmapped Width_Degrade Values (3'b000, 3'b100..3'b111)
    // =========================================================================
    foreach (invalid_widths[w]) begin
      set_width_degrade(invalid_widths[w]);

      // Test invalid Width_Degrade in LFSR Mode
      prepare_lfsr_data(0, lfsr_data, comp_data_lfsr);
      send_lfsr_pattern(lfsr_data, comp_data_lfsr, cfg_threshold);

      // Test invalid Width_Degrade in Per-Lane ID Mode
      prepare_lane_id_data(Suff_Frames, 0, lane_ids_data, comp_data_id);
      send_lane_id_pattern(lane_ids_data, comp_data_id);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_CORNER_CASES_SEQUENCE_SVH
