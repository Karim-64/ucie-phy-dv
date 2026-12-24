`ifndef EG_WIDTH_DEGRADE_MATRIX_SEQ_SVH
`define EG_WIDTH_DEGRADE_MATRIX_SEQ_SVH

// Comprehensive Width_Degrade & Width_Degrade_Update Matrix (Option B + Option 2)
class eg_width_degrade_matrix_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_width_degrade_matrix_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_width_degrade_matrix_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [2:0] legal_seq[6]      = '{3'b011, 3'b001, 3'b010, 3'b011, 3'b010, 3'b001};
    logic [4:0] upd_states[6]     = '{_MBINIT_REPAIRMB, _MBTRAIN_REPAIR, _LINKINIT, _ACTIVE, _LINKINIT, _ACTIVE};
    logic [2:0] illegal_widths[5] = '{3'b000, 3'b100, 3'b101, 3'b110, 3'b111};

    send_reset(reset_cycles);

    // Reset default = 3'b011 without pulsing Width_Degrade_Update (pin holds 001 / 000)
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    run_active_chunk(.frames(4), .wd(3'b001));
    drive_cycles(2, .state(_RESET), .valid(1'b0), .wd(3'b000));
    run_active_chunk(.frames(4), .wd(3'b000));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Cycle Width_Degrade across 0..7 with WDU = 0 while idle and mid-chunk (zero effect)
    for (int unsigned w = 0; w < 8; w++)
      drive_cycle(.state(_ACTIVE), .valid(1'b0), .wd(w[2:0]));
    for (int unsigned w = 0; w < 8; w++)
      drive_cycle(.state(_ACTIVE), .valid(w < 4), .wd(w[2:0]));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Idle capture across all legal transitions in multiple states (1-cycle capture latency)
    foreach (legal_seq[i]) begin
      int unsigned fr = (legal_seq[i] == 3'b011) ? 4 : 8;
      update_width(upd_states[i], legal_seq[i]);
      run_active_chunk(.frames(fr), .wd(3'b000)); // starts next cycle, pin irrelevant
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    end

    // Mid-window lockout (WDU=1 while busy in _ACTIVE and in Bring-Up must be ignored)
    update_width(_LINKINIT, 3'b011);
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b1)); // T0..T3
    update_width(_ACTIVE, 3'b001);                  // T4 mid-chunk (low_x8) -> ignored!
    update_width(_ACTIVE, 3'b000);                  // T5 mid-chunk (illegal) -> ignored!
    update_width(_ACTIVE, 3'b011);                  // T6 mid-chunk (x16) -> ignored!
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    run_active_chunk(.frames(4));                   // must still be 3'b011!
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Mid-Bring-Up lockout across VALID_TRAIN, PER_LANE_ID, DATA_LFSR
    foreach (upd_states[i]) begin
      if (i < 3) begin
        logic [4:0] b_st = (i == 0) ? _MBINIT_REPAIRVAL : ((i == 1) ? _MBINIT_REPAIRMB : _MBTRAIN_DATAVREF);
        drive_cycles(1, .state(b_st), .valid(1'b0));
        arm_bringup(b_st, 2);
        drive_cycles(4, .state(b_st), .valid(1'b1));
        update_width(b_st, 3'b010);                 // mid-test -> ignored!
        if (is_valid_train_state(b_st))
          drive_cycle(.state(b_st), .valid(1'b0), .ds(1'b1));
        else
          drive_cycle(.state(b_st), .valid(1'b0), .cd(1'b1));
      end
    end
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    run_active_chunk(.frames(4));                   // must still be 3'b011!
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Exact termination-cycle unlock in _ACTIVE, VALID_TRAIN, PER_LANE_ID, DATA_LFSR
    send_valid_frames(_ACTIVE, 4);
    update_width(_ACTIVE, 3'b001, .ds(1'b1));       // T32 Detec_succ + WDU -> captures 001!
    send_valid_frames(_ACTIVE, 8);
    update_width(_ACTIVE, 3'b010, .vfe(1'b1));      // T64 Valid_Frame_Error + WDU -> captures 010!
    run_active_chunk(.frames(8));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Bring-Up termination-cycle unlock
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    send_valid_frames(_MBINIT_REPAIRVAL, 1);
    update_width(_MBINIT_REPAIRVAL, 3'b011, .ds(1'b1));
    arm_bringup(_MBINIT_REPAIRMB, 2);
    send_valid_frames(_MBINIT_REPAIRMB, 1);
    update_width(_MBINIT_REPAIRMB, 3'b001, .cd(1'b1));
    arm_bringup(_MBTRAIN_DATAVREF, 2);
    send_valid_frames(_MBTRAIN_DATAVREF, 1);
    update_width(_MBTRAIN_DATAVREF, 3'b010, .cd(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    run_active_chunk(.frames(8));                   // uses 3'b010!
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // All 5 illegal widths -> _ACTIVE suppressed, Bring-Up immune, 3 recovery paths
    foreach (illegal_widths[i]) begin
      update_width(_LINKINIT, illegal_widths[i]);
      send_valid_frames(_ACTIVE, 2, illegal_widths[i]); // Cycle-0 & normal _ACTIVE suppressed
      if (i == 0) begin
        // Verify Bring-Up immunity while illegal width is latched
        run_bringup_window(_MBINIT_REPAIRVAL, 1);
        run_bringup_window(_MBINIT_REVERSALMB, 1);
        run_bringup_window(_MBTRAIN_DATAVREF, 1);
      end
      // Recovery path varies across iterations: legal update, _RESET, RST_n=0
      if (i % 3 == 0)      update_width(_LINKINIT, 3'b011);
      else if (i % 3 == 1) drive_cycles(2, .state(_RESET), .valid(1'b0));
      else                 send_reset(2);
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
      run_active_chunk(.frames(4));
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    end

    // Boundary updates on T0 start cycle & zero-gap B2B T32
    update_width(_LINKINIT, 3'b011);
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    update_width(_ACTIVE, 3'b001, .valid(1'b1));    // T0 start cycle: uses 011 on T0, 001 on T1+
    drive_cycles(3, .state(_ACTIVE), .valid(1'b1));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b0));
    update_width(_ACTIVE, 3'b010, .valid(1'b1), .ds(1'b1)); // B2B T_end: uses 001 on boundary, 010 on T+1+
    drive_cycles(3, .state(_ACTIVE), .valid(1'b1));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // WDU=1 during RST_n=0 and during LTSM_State=_RESET -> width stays 3'b011
    drive_cycle(.rst_n(1'b0), .state(_RESET), .wd(3'b001), .wdu(1'b1));
    drive_cycle(.rst_n(1'b1), .state(_RESET), .wd(3'b111), .wdu(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    run_active_chunk(.frames(4));

    finish_drain();
  endtask
endclass

`endif // EG_WIDTH_DEGRADE_MATRIX_SEQ_SVH
