`ifndef VALID_CHECKER_MBRX_VC_MBTRAIN_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_MBTRAIN_SEQ_SVH

class valid_checker_mbrx_VC_mbtrain_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_mbtrain_seq)

  function new(string name = "valid_checker_mbrx_VC_mbtrain_seq");
    super.new(name);
  endfunction

  // ---------------------------------------------------------------
  // Threshold boundary cases (existing)
  // ---------------------------------------------------------------
  virtual task run_mbtrain_case(
    LTSM_states st,
    int num_err,
    logic [ERROR_THRESHOLD_LENGTH-1:0] thresh,
    bit with_enable_drop
  );
    send_test_with_n_ui_errors(st, num_err, thresh);
    if(with_enable_drop) drop_en(st);
  endtask

  virtual task test_zero_errors(LTSM_states st, bit en);
    run_mbtrain_case(st, 0, 16'h0000, en);
  endtask

  virtual task test_one_error_zero_threshold(LTSM_states st, bit en);
    run_mbtrain_case(st, 1, 16'h0000, en);
  endtask

  virtual task test_one_error_last_bit_zero_threshold(LTSM_states st, bit en);
    send_n_frames(.st(st), .n(Total_Iterations - 1), .error_threshold(0));
    send_frame(.st(st), .err_mask(8'h80), .error_threshold(0));
    if(en) drop_en(st);
  endtask

  virtual task test_one_error_equals_threshold(LTSM_states st, bit en);
    run_mbtrain_case(st, 1, 16'h0001, en);
  endtask

  virtual task test_errors_equal_threshold(LTSM_states st, bit en);
    run_mbtrain_case(st, 16, 16'h0010, en);
  endtask

  virtual task test_errors_one_above_threshold(LTSM_states st, bit en);
    run_mbtrain_case(st, 17, 16'h0010, en);
  endtask

  virtual task test_multi_error_under_threshold(LTSM_states st, bit en);
    for (int f = 0; f < Total_Iterations; f++) begin
      if (f == 0)
        send_frame(st, 8'b00001111, 1'b1, 3'b011, 1'b0, 16'h0009);
      else if (f == 1)
        send_frame(st, 8'b11110000, 1'b1, 3'b011, 1'b0, 16'h0009);
      else
        send_frame(st, 8'b00000000, 1'b1, 3'b011, 1'b0, 16'h0009);
    end

    if (en) drop_en(st);
  endtask

  virtual task test_max_iteration_errors_at_threshold(LTSM_states st, bit en);
    run_mbtrain_case(st, Total_Iterations, 16'h007F, en);
  endtask

  virtual task test_all_ui_errors_high_threshold(LTSM_states st, bit en);
    for (int f = 0; f < Total_Iterations; f++) begin
      send_frame(
        st,
        8'b11111111,
        1'b1,
        3'b011,
        1'b0,
        16'hFFFF
      );
    end

    if (en) drop_en(st);
  endtask

  virtual task test_threshold_change_mid_test(LTSM_states st);
    // First 64 frames: one error, threshold = 2
    send_n_frames(
      .st(st),
      .n(Total_Iterations/2),
      .error_frame(0),
      .error_bit(0),
      .width_degrade(3'b011),
      .error_threshold(16'h0002)
    );

    // Change threshold to 0 during the same test
    // Next 64 frames: no errors
    send_n_frames(
      .st(st),
      .n(Total_Iterations/2),
      .error_frame(1),
      .error_bit(1),
      .width_degrade(3'b011),
      .error_threshold(16'h0001)
    );

  endtask

  virtual task test_threshold_change_mid_test_random(LTSM_states st);
    int split_point;
    int remaining_frames;
    logic [ERROR_THRESHOLD_LENGTH-1:0] old_thresh;
    logic [ERROR_THRESHOLD_LENGTH-1:0] new_thresh;

    repeat (5) begin

      // Randomly choose the threshold change point
      split_point = $urandom_range(Total_Iterations-1, 1);
      remaining_frames = Total_Iterations - split_point;

      // Randomize old and new thresholds
      old_thresh = $urandom_range(0, 3);
      new_thresh = $urandom_range(0, 3);

      `uvm_info(get_type_name(),
        $sformatf("Threshold change at frame %0d: %0d -> %0d",
                  split_point, old_thresh, new_thresh),
        UVM_MEDIUM)

      // First part: one error in the first frame
      send_n_frames(
        .st(st),
        .n(split_point),
        .error_frame(0),
        .error_bit(0),
        .width_degrade(3'b011),
        .error_threshold(old_thresh)
      );

      // Second part: remaining frames without errors
      send_n_frames(
        .st(st),
        .n(remaining_frames),
        .error_frame(-1),
        .error_bit(-1),
        .width_degrade(3'b011),
        .error_threshold(new_thresh)
      );

      // Clear counters before the next run
      drop_en(st);
    end
  endtask

  // ---------------------------------------------------------------
  // NEW: Detec_succ / Valid_Frame_Error must be a single-cycle pulse,
  // not a level that stays asserted while Valid_EN remains high after
  // the 128th iteration (the same class of issue as README Known
  // Issue #1, here checked for the MBTRAIN states).
  // ---------------------------------------------------------------
  virtual task test_detec_succ_is_pulse(LTSM_states st);
    send_test_with_n_ui_errors(st, 0, 16'h0000);   // 0 errors, threshold 0 -> pass
    repeat (16)
      send_frame(st, 8'h00, 1'b1, 3'b011, 1'b0, 16'h0000);   // keep EN high, Detec_succ must drop
  endtask

  virtual task test_valid_frame_error_is_pulse(LTSM_states st);
    send_test_with_n_ui_errors(st, 1, 16'h0000);   // 1 error, threshold 0 -> fail
    repeat (16)
      send_frame(st, 8'h00, 1'b1, 3'b011, 1'b0, 16'h0000);   // keep EN high, Valid_Frame_Error must drop
  endtask

  virtual task run_suite(LTSM_states st, bit en);
    test_zero_errors(st, en);
    test_one_error_zero_threshold(st, en);
    test_one_error_equals_threshold(st, en);
    test_one_error_last_bit_zero_threshold(st, en);
    test_errors_equal_threshold(st, en);
    test_errors_one_above_threshold(st, en);
    test_multi_error_under_threshold(st, en);
    test_max_iteration_errors_at_threshold(st, en);
    test_all_ui_errors_high_threshold(st, en);
  endtask

  // ---------------------------------------------------------------
  // NEW: Valid_EN drop in the middle of a running test (not after it)
  // ---------------------------------------------------------------
  virtual task run_mbtrain_case_with_mid_test_drop(
    LTSM_states st,
    logic [ERROR_THRESHOLD_LENGTH-1:0] thresh,
    int drop_cycles = 4
  );
    send_n_frames(.st(st), .n(Total_Iterations/2), .width_degrade(3'b011), .error_threshold(thresh));

    repeat (drop_cycles)
      drive_vc_item(.ltsm_state(st), .valid_en(1'b0), .error_threshold(thresh));

    send_n_frames(.st(st), .n(Total_Iterations/2), .width_degrade(3'b011), .error_threshold(thresh));
  endtask

  // ---------------------------------------------------------------
  // Back-to-back across the 3 MBTRAIN states, no reset/drop between
  // them -> each state's counters must re-arm on their own.
  //
  // FIXED: the original version left the first sub-test's Total_Errors
  // at 0 (0 injected errors), so a leftover, un-cleared Total_Errors
  // (README Known Issue #2) was invisible - the "stale" value was 0,
  // which never corrupted the next test. Here VALVREF intentionally
  // ends with a nonzero but passing Total_Errors (5 <= 10), so the
  // next state (VALTRAINCENTER) starting with 0 new errors but a
  // tighter threshold (4) exposes the bug: a correct re-arm gives
  // 0 <= 4 -> PASS, but the un-cleared RTL counter carries the stale
  // 5 forward -> 5 > 4 -> wrongly FAILS.
  // ---------------------------------------------------------------
  virtual task run_back_to_back_states();
    send_test_with_n_ui_errors(_MBTRAIN_VALVREF, 5, 16'h000A);           // 5 <= 10 -> pass, Total_Errors left at 5
    send_test_with_n_ui_errors(_MBTRAIN_VALTRAINCENTER, 0, 16'h0004);    // fresh test, 0 new errors, 0 <= 4 -> must PASS
    send_test_with_n_ui_errors(_MBTRAIN_VALTRAINVREF, 0, 16'h0000);      // fresh test, 0 new errors, 0 <= 0 -> must PASS
  endtask

  virtual task body();
    `uvm_info(get_type_name(), "CAT-04: MBTRAIN error-threshold detection", UVM_LOW)

    enter_ltsm_reset();

    // threshold boundary tests
    run_suite(_MBTRAIN_VALVREF, 1);
    run_suite(_MBTRAIN_VALTRAINCENTER, 1);
    run_suite(_MBTRAIN_VALTRAINVREF, 1);

    run_suite(_MBTRAIN_VALVREF, 0);
    run_suite(_MBTRAIN_VALTRAINCENTER, 0);
    run_suite(_MBTRAIN_VALTRAINVREF, 0);

    enter_ltsm_reset();

    // mid-test Valid_EN drop, in each of the 3 states
    run_mbtrain_case_with_mid_test_drop(_MBTRAIN_VALVREF, 16'h0000);
    enter_ltsm_reset();
    run_mbtrain_case_with_mid_test_drop(_MBTRAIN_VALTRAINCENTER, 16'h0000);
    enter_ltsm_reset();
    run_mbtrain_case_with_mid_test_drop(_MBTRAIN_VALTRAINVREF, 16'h0000);
    enter_ltsm_reset();

    // result pulse width, in each of the 3 states
    test_detec_succ_is_pulse(_MBTRAIN_VALVREF);
    enter_ltsm_reset();
    test_detec_succ_is_pulse(_MBTRAIN_VALTRAINCENTER);
    enter_ltsm_reset();
    test_detec_succ_is_pulse(_MBTRAIN_VALTRAINVREF);
    enter_ltsm_reset();

    test_valid_frame_error_is_pulse(_MBTRAIN_VALVREF);
    enter_ltsm_reset();
    test_valid_frame_error_is_pulse(_MBTRAIN_VALTRAINCENTER);
    enter_ltsm_reset();
    test_valid_frame_error_is_pulse(_MBTRAIN_VALTRAINVREF);
    enter_ltsm_reset();

    // deterministic mid-test threshold change, in each of the 3 states
    test_threshold_change_mid_test(_MBTRAIN_VALVREF);
    enter_ltsm_reset();
    test_threshold_change_mid_test(_MBTRAIN_VALTRAINCENTER);
    enter_ltsm_reset();
    test_threshold_change_mid_test(_MBTRAIN_VALTRAINVREF);
    enter_ltsm_reset();

    // randomized mid-test threshold changes, in each of the 3 states
    test_threshold_change_mid_test_random(_MBTRAIN_VALVREF);
    test_threshold_change_mid_test_random(_MBTRAIN_VALTRAINCENTER);
    test_threshold_change_mid_test_random(_MBTRAIN_VALTRAINVREF);

    enter_ltsm_reset();

    // back-to-back across the 3 states
    run_back_to_back_states();

    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_MBTRAIN_SEQ_SVH
