`ifndef EG_MID_WINDOW_ABORT_SEQ_SVH
`define EG_MID_WINDOW_ABORT_SEQ_SVH

// Mid-Chunk / Mid-Test Silent State-Change Aborts on T5 (Valid=0, Chunk_Marker=1) (Bugs #5C & #2)
class eg_mid_window_abort_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_mid_window_abort_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_mid_window_abort_seq");
    super.new(name);
  endfunction

  // Drive T0..T4 (Valid = 1,1,1,1,0) so Chunk_Marker = 1 entering T5 with Valid = 0
  task run_t0_to_t4(logic [4:0] st, logic [2:0] wd = 3'b011);
    drive_cycles(4, .state(st), .valid(1'b1), .wd(wd)); // T0..T3
    drive_cycles(1, .state(st), .valid(1'b0), .wd(wd)); // T4
  endtask

  virtual task body();
    send_reset(reset_cycles);

    // Leg 1: _ACTIVE (x16) T0..T4 -> T5 jump to _TRAINERROR
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    run_t0_to_t4(_ACTIVE, 3'b011);
    drive_cycles(2, .state(_TRAINERROR), .valid(1'b0));

    // Leg 2: _ACTIVE (x8 3'b001) T0..T4 -> T5 jump to _RESET -> _ACTIVE (verify x16 restored)
    update_width(_LINKINIT, 3'b001);
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    run_t0_to_t4(_ACTIVE, 3'b001);
    drive_cycles(2, .state(_RESET), .valid(1'b0));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(3'b001));
    run_active_chunk(.frames(4), .wd(3'b001)); // must run as x16
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Leg 3: _ACTIVE T0..T4 -> T5 jump to _MBINIT_REPAIRVAL (Valid=0 on T5..T6, Valid=1 on T7)
    run_t0_to_t4(_ACTIVE, 3'b011);
    drive_cycles(2, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 1); // unarmed -> Vchk_EN stays 0

    // _MBTRAIN_DATAVREF T0..T4 -> T5 jump to _ACTIVE (Valid=0 on T5..T7, fresh chunk on T8)
    drive_cycles(1, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    arm_bringup(_MBTRAIN_DATAVREF, 2);
    run_t0_to_t4(_MBTRAIN_DATAVREF);
    drive_cycles(3, .state(_ACTIVE), .valid(1'b0)); // T5..T7: all enables must be 0 immediately!
    run_active_chunk(.frames(4), .wd(3'b011));      // T8+: clean recovery
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // _MBINIT_REPAIRVAL T0..T4 -> T5 jump to _ACTIVE (Valid=0 on T5..T6)
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    run_t0_to_t4(_MBINIT_REPAIRVAL);
    drive_cycles(2, .state(_ACTIVE), .valid(1'b0)); // T5..T6: all enables must be 0

    finish_drain();
  endtask
endclass

`endif // EG_MID_WINDOW_ABORT_SEQ_SVH
