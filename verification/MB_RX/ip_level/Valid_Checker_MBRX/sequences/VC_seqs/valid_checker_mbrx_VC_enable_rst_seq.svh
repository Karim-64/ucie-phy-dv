`ifndef VALID_CHECKER_MBRX_VC_IDLE_STATES_AND_RESET_SEQ_SVH
`define VALID_CHECKER_MBRX_VC_IDLE_STATES_AND_RESET_SEQ_SVH

class vc_idle_states_and_reset_seq extends valid_checker_mbrx_VC_base_seq;
  `uvm_object_utils(vc_idle_states_and_reset_seq)

  function new(string name = "vc_idle_states_and_reset_seq");
    super.new(name);
  endfunction

  virtual task test_chunk_result_sticks_on_direct_state_switch(
    LTSM_states next_st,
    bit chunk_errored   // 1 -> end the chunk with an error (Chunk_Errored), 0 -> clean (Chunk_Error_Free)
  );
    enter_ltsm_reset();
    apply_width(.wd(3'b011), .hold(_ACTIVE));

    // finish one normal 4-frame chunk; last frame optionally errored
    send_n_frames(.st(_ACTIVE), .n(3), .width_degrade(3'b011));
    send_frame(.st(_ACTIVE), .err_mask(chunk_errored ? 8'h01 : 8'h00),
               .valid_en(1'b1), .width_degrade(3'b011));
    // Chunk_Error_Free/Chunk_Errored pulsed on the last UI above.

    // Jump straight into another checker state, Valid_EN still high,
    // no idle cycle in between.
    drive_vc_item(.ltsm_state(next_st), .valid_en(1'b1), .width_degrade(3'b011));
    drive_vc_item(.ltsm_state(next_st), .valid_en(1'b1), .width_degrade(3'b011));
  endtask


  virtual task body();
    LTSM_states idle_st;
    // CHANGE FILE NAME

    `uvm_info(get_type_name(), "CAT-06: non-checker states + RST_n mid-UI + EN drop in REPAIRVAL/MBTRAIN", UVM_LOW)

    // ---------------------------------------------------------------
    // 1) RST_n asserted mid-UI
    // ---------------------------------------------------------------
    enter_ltsm_reset();
    apply_width(.wd(3'b011), .hold(_ACTIVE));

    send_n_frames(.st(_ACTIVE), .n(1), .width_degrade(3'b011));
    send_ui(.st(_ACTIVE), .ui(0), .valid_en(1'b1), .width_degrade(3'b011));
    send_ui(.st(_ACTIVE), .ui(1), .valid_en(1'b1), .width_degrade(3'b011), .rst_n(1'b0));  // reset asserted
    send_chunk(.wd(3'b011));

    enter_ltsm_reset();
    apply_width(.wd(3'b011), .hold(_ACTIVE));
    send_chunk(.wd(3'b011));   // recovery check

    // ---------------------------------------------------------------
    // 2) sweep every non-checker state
    // ---------------------------------------------------------------
    for (int s = 0; s < 25; s++) begin
      idle_st = LTSM_states'(s[4:0]);
      if (valid_checker_mbrx_VC_sequence_item::is_checker_state(idle_st))
        continue;
      repeat (4)
        send_frame(.st(idle_st), .err_mask('0), .valid_en(1'b1), .width_degrade(3'b011));
    end

    // ---------------------------------------------------------------
    // 3) Valid_EN drop for a full frame in REPAIRVAL and MBTRAIN
    //    (_ACTIVE is covered by vc_active_enable_then_drop_seq)
    // ---------------------------------------------------------------
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(2));
    send_frame(.st(_MBINIT_REPAIRVAL), .err_mask('0), .valid_en(1'b0));
    send_n_frames(.st(_MBINIT_REPAIRVAL), .n(2));

    send_n_frames(.st(_MBTRAIN_VALVREF), .n(2), .error_threshold(16'h0010));
    send_frame(.st(_MBTRAIN_VALVREF), .err_mask('0), .valid_en(1'b0), .error_threshold(16'h0010));
    send_n_frames(.st(_MBTRAIN_VALVREF), .n(2));

     // ---------------------------------------------------------------
    // 4) RST_n asserted while already in a non-checker state
    // ---------------------------------------------------------------
    drive_vc_item(.ltsm_state(_SBINIT), .valid_en(1'b1));
    drive_vc_item(.ltsm_state(_SBINIT), .valid_en(1'b1), .rst_n(1'b0));
    drive_vc_item(.ltsm_state(_SBINIT), .valid_en(1'b1)); // rst_n back to 1
    drive_vc_item(.ltsm_state(_SBINIT), .valid_en(1'b1));   

    // ---------------------------------------------------------------
    // 5) Valid_EN drop for a full frame while in a non-checker state
    //    (should be a no-op: idle states never produce outputs anyway)
    // ---------------------------------------------------------------
    send_frame(.st(_MBINIT_CAL), .err_mask('0), .valid_en(1'b1));
    send_frame(.st(_MBINIT_CAL), .err_mask('0), .valid_en(1'b0));
    send_frame(.st(_MBINIT_CAL), .err_mask('0), .valid_en(1'b1));

    // ---------------------------------------------------------------
    // 6) RST_n toggled back-to-back a few times
    // ---------------------------------------------------------------
    repeat (3) begin
      drive_vc_item(.ltsm_state(_RESET), .rst_n(1'b0));
      drive_vc_item(.ltsm_state(_RESET), .rst_n(1'b1));
    end
    enter_ltsm_reset();
    send_chunk(.wd(3'b011));   // final sanity check after the toggling

    // ---------------------------------------------------------------
    // 7) Chunk_Error_Free/Chunk_Errored stuck on a direct checker-state
    //    switch mid-chunk result (see task comment above)
    // ---------------------------------------------------------------
    test_chunk_result_sticks_on_direct_state_switch(_MBINIT_REPAIRVAL, 1'b0);  // Chunk_Error_Free case
    test_chunk_result_sticks_on_direct_state_switch(_MBINIT_REPAIRVAL, 1'b1);  // Chunk_Errored case
    test_chunk_result_sticks_on_direct_state_switch(_MBTRAIN_VALVREF, 1'b0);
    test_chunk_result_sticks_on_direct_state_switch(_MBTRAIN_VALVREF, 1'b1);

    enter_ltsm_reset();
    drive_vc_idle(2);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_IDLE_STATES_AND_RESET_SEQ_SVH