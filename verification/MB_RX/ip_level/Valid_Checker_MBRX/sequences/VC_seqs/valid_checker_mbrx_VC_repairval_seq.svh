`ifndef VALID_CHECKER_MBRX_VC_REPAIRVAL_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_REPAIRVAL_SEQ_SVH

// CAT-03: MBINIT.REPAIRVAL - 128 iterations, success iff at least
// 16 CONSECUTIVE error-free iterations occurred anywhere in the test
// (UCIe 4.5.3.3.4). Covers the consecutive-run boundaries, the result
// pulse width, and re-arm for back-to-back tests.
class valid_checker_mbrx_VC_repairval_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(valid_checker_mbrx_VC_repairval_seq)
  `uvm_declare_p_sequencer(valid_checker_mbrx_VC_sequencer)

  function new(string name = "valid_checker_mbrx_VC_repairval_seq");
    super.new(name);
  endfunction

  // ---------------------------------------------------------------
  // Consecutive-run boundary tests
  // ---------------------------------------------------------------

  // Test: all 128 iterations clean -> longest run = 128 >= 16 -> pass
  virtual task test_all_clean();
    send_n_frames(_MBINIT_REPAIRVAL, Total_Iterations);
  endtask

  // Test: every single iteration has an error -> longest run = 0 -> fail
  virtual task test_all_error();
    repeat (Total_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);
  endtask

  // Test: same as above, but the capping error sits on a chosen UI of the
  // frame (0..7). UI7 exercises the Frame_Error path (error on the very
  // last UI of the frame), the others exercise the Test_Failed path.
  // Longest clean run = 15 -> must fail.
  virtual task test_longest_run_15_fails_at_ui(int ui);
    for (int f = 0; f < Total_Iterations; f += Cons_Iterations) begin
      send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Cons_Iterations - 1), .width_degrade(3'b011));
      send_frame(_MBINIT_REPAIRVAL, (8'h01 << ui));
    end
  endtask

  // Test: exactly 16 consecutive clean iterations, then EVERY
  // remaining iteration has an error -> must still PASS (success is
  // sticky once the 16-run is reached, per "at least 16" in the spec)
  virtual task test_exactly_16_then_errors();
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Cons_Iterations), .width_degrade(3'b011));   // the winning run
    repeat (Total_Iterations - Cons_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);                                               // errors after, must not undo the pass
  endtask

  // Test: 20 errors, then a 16-iteration clean run in the MIDDLE of
  // the test, then errors again -> the middle run is enough on its
  // own -> pass, trailing errors must not undo it
  virtual task test_middle_16_run_then_errors();
    repeat (20)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Cons_Iterations), .width_degrade(3'b011));
    repeat (Total_Iterations - 20 - Cons_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);
  endtask

  // Test: the winning 16-run ends exactly on iteration 128 (errors in
  // 1-112, clean 113-128) -> Count_MB_cons == 15 before the last frame and
  // the last frame is clean -> the (Cons_Iterations-1 && !(Test_Failed ||
  // Frame_Error)) term must give PASS.
  virtual task test_16_run_ending_on_last_iteration();
    repeat (Total_Iterations - Cons_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'hFF);
    repeat (Cons_Iterations)
      send_frame(_MBINIT_REPAIRVAL);
  endtask

  // Test: 112 errored iterations, 15 clean, then the LAST iteration has an
  // error on UI `ui` -> longest run = 15 -> must FAIL.
  //   ui = 0..6 : blocked by Test_Failed
  //   ui = 7    : blocked by Frame_Error only
  virtual task test_15_run_then_error_on_last(int ui = 0);
    repeat (Total_Iterations - Cons_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'hFF);
    repeat (Cons_Iterations - 1)
      send_frame(_MBINIT_REPAIRVAL);
    send_frame(_MBINIT_REPAIRVAL, (8'h01 << ui));
  endtask

  // Test: the pattern is also accepted with Width_Degrade != 3'b011
  // (REPAIRVAL must not depend on the width) -> pass
  virtual task test_width_degrade_ignored();
    apply_width(3'b001, _MBINIT_REPAIRVAL);
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Total_Iterations), .width_degrade(3'b001));
  endtask

  // ---------------------------------------------------------------
  // Result pulse width
  // ---------------------------------------------------------------

  // Test: Detec_succ must be a single-cycle pulse, not a level that
  // stays high while Valid_EN remains asserted after the test ends.
  virtual task test_detec_succ_is_pulse();
    send_n_frames(_MBINIT_REPAIRVAL, Total_Iterations);   // 128 clean -> pass
    repeat (16)
      send_frame(_MBINIT_REPAIRVAL);                      // keep EN high, check Detec_succ drops
  endtask

  // Test: Valid_Frame_Error must also be a single-cycle pulse.
  virtual task test_valid_frame_error_is_pulse();
    repeat (Total_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);               // every iteration errored -> fail
    repeat (8)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);               // keep EN high, check it drops
  endtask

  // Test: reference case for the pulse - Valid_EN drops right after the
  // 128th iteration, so the result is a clean 1-cycle pulse (pass).
  virtual task test_pass_pulse_with_en_drop();
    send_n_frames(_MBINIT_REPAIRVAL, Total_Iterations);
    drop_en(_MBINIT_REPAIRVAL);
  endtask

  // Same, for the fail result.
  virtual task test_fail_pulse_with_en_drop();
    repeat (Total_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);
    drop_en(_MBINIT_REPAIRVAL);
  endtask

  // ---------------------------------------------------------------
  // Enable / state interruptions
  // ---------------------------------------------------------------

  // Test: Valid_EN low for the whole time -> checker idle, no outputs
  virtual task test_valid_en_low_no_result();
    repeat (Total_Iterations)
      send_frame(.st(_MBINIT_REPAIRVAL), .err_mask(8'h00), .valid_en(1'b0));
  endtask

  // Test: Valid_EN drops exactly in the middle of a running test (after
  // 64 of 128 iterations). Per the RTL's idle branch, dropping Valid_EN
  // clears Count_MB_total/Count_MB_cons immediately -> this is NOT a
  // pause-and-resume of the same test
  virtual task test_valid_en_drop_mid_test();
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Total_Iterations/2), .width_degrade(3'b011));   // first 64, clean (discarded by the drop below)

    drive_vc_item(.ltsm_state(_MBINIT_REPAIRVAL), .valid_en(1'b0));   // drop mid-test

    send_n_frames(_MBINIT_REPAIRVAL, Total_Iterations);   // a fresh, complete 128-iteration test -> must pass
  endtask

  // Test: Valid_EN drops in the MIDDLE of a frame (after UI2, with an error
  // on UI1). Count and Test_Failed must be cleared, so a fresh test whose
  // pass depends on its very first frame (16 clean then all errors) passes.
  virtual task test_valid_en_drop_mid_frame();
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(10), .width_degrade(3'b011));
    send_ui(_MBINIT_REPAIRVAL, 0);
    send_ui(_MBINIT_REPAIRVAL, 1, 1'b1);                  // error on UI1 (Test_Failed set)
    send_ui(_MBINIT_REPAIRVAL, 2);
    drive_vc_item(.ltsm_state(_MBINIT_REPAIRVAL), .valid_en(1'b0));
    test_exactly_16_then_errors();                        // must PASS: no stale Test_Failed / Count / Count_MB_cons
  endtask

  // Test: 15 clean iterations, Valid_EN drops for 1 cycle, 1 clean iteration,
  // then errors -> the drop clears Count_MB_cons, longest run = 1 -> FAIL
  // (a stale Count_MB_cons == 15 would wrongly give PASS).
  virtual task test_valid_en_drop_resets_run();
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Cons_Iterations - 1), .width_degrade(3'b011));
    drive_vc_item(.ltsm_state(_MBINIT_REPAIRVAL), .valid_en(1'b0));
    send_frame(_MBINIT_REPAIRVAL);
    repeat (Total_Iterations - 1)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);
  endtask

  // Test: LTSM leaves REPAIRVAL mid-test (Valid_EN stays high in another,
  // non-checker state), then re-enters -> counters cleared, fresh test passes.
  virtual task test_state_exit_mid_test();
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(Total_Iterations/2), .width_degrade(3'b011));
    repeat (2)
      drive_vc_item(.ltsm_state(_MBINIT_REPAIRCLK), .valid_en(1'b1));
    test_exactly_16_then_errors();                        // must PASS
  endtask

  // ---------------------------------------------------------------
  // Re-arm for back-to-back tests
  // ---------------------------------------------------------------

  // Test: a passing test immediately followed by a failing one, with
  // Valid_EN never dropping between them. The second test's counters
  // (Count_MB_total, Count_MB_cons) must re-arm on their own.
  virtual task test_back_to_back_no_drop();
    send_n_frames(_MBINIT_REPAIRVAL, Total_Iterations);              // pass
    repeat (Total_Iterations)
      send_frame(_MBINIT_REPAIRVAL, 8'h01);                          // fail, must not be affected by the pass above
  endtask

  virtual task body();
    `uvm_info(get_type_name(), "CAT-03: MBINIT.REPAIRVAL - consecutive detection, pulse, re-arm", UVM_LOW)

    enter_ltsm_reset();

    test_all_clean();
    enter_ltsm_reset();

    test_all_error();
    enter_ltsm_reset();

    // capping error on every UI position (UI7 -> Frame_Error path)
    for (int ui = 0; ui < FRAME_LENGTH; ui++) begin
      test_longest_run_15_fails_at_ui(ui);
      enter_ltsm_reset();
    end

    test_exactly_16_then_errors();
    enter_ltsm_reset();

    test_middle_16_run_then_errors();
    enter_ltsm_reset();

    test_16_run_ending_on_last_iteration();
    enter_ltsm_reset();

    test_15_run_then_error_on_last(4);
    enter_ltsm_reset();

    test_width_degrade_ignored();
    enter_ltsm_reset();

    test_detec_succ_is_pulse();
    enter_ltsm_reset();

    test_valid_frame_error_is_pulse();
    enter_ltsm_reset();

    test_pass_pulse_with_en_drop();
    enter_ltsm_reset();

    test_fail_pulse_with_en_drop();
    enter_ltsm_reset();

    test_valid_en_low_no_result();
    enter_ltsm_reset();

    test_valid_en_drop_mid_test();
    enter_ltsm_reset();

    test_valid_en_drop_mid_frame();
    enter_ltsm_reset();

    test_valid_en_drop_resets_run();
    enter_ltsm_reset();

    test_state_exit_mid_test();
    enter_ltsm_reset();

    test_back_to_back_no_drop();

    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_REPAIRVAL_SEQ_SVH
