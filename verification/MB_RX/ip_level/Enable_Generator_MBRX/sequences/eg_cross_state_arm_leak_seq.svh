`ifndef EG_CROSS_STATE_ARM_LEAK_SEQ_SVH
`define EG_CROSS_STATE_ARM_LEAK_SEQ_SVH

// Cross-State Armed Leakage (Arm State A with Valid=0 -> Enter State B Unarmed) (Bug #2)
class eg_cross_state_arm_leak_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_cross_state_arm_leak_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_cross_state_arm_leak_seq");
    super.new(name);
  endfunction

  task check_pair(logic [4:0] st_a, logic [4:0] st_b);
    drive_cycles(1, .state(st_a), .valid(1'b0));
    arm_bringup(st_a, 2);                       // Armed in State A, Valid stays 0
    drive_cycles(1, .state(st_b), .valid(1'b0)); // Switch to State B without Test_Resp
    send_valid_frames(st_b, 2);                 // Must stay unarmed (enables = 0)
    drive_cycles(2, .state(st_b), .valid(1'b0));
    // Follow-up Bug #1 + #2 check: arming State B while idle must NOT fire until fresh Valid edge
    arm_bringup(st_b, 2);
    send_valid_frames(st_b, 1);
    if (is_valid_train_state(st_b))
      drive_cycle(.state(st_b), .valid(1'b0), .ds(1'b1));
    else
      drive_cycle(.state(st_b), .valid(1'b0), .cd(1'b1));
    drive_cycles(1, .state(st_b), .valid(1'b0));
  endtask

  virtual task body();
    send_reset(reset_cycles);

    // 1. Direct Bring-Up -> Bring-Up pairs across all category combinations
    check_pair(_MBINIT_REPAIRVAL,  _MBTRAIN_VALVREF);          // VALID_TRAIN -> VALID_TRAIN
    check_pair(_MBINIT_REPAIRVAL,  _MBINIT_REVERSALMB);        // VALID_TRAIN -> PER_LANE_ID
    check_pair(_MBINIT_REPAIRMB,   _MBTRAIN_DATAVREF);         // PER_LANE_ID -> DATA_LFSR
    check_pair(_MBTRAIN_DATAVREF,  _MBTRAIN_DATATRAINCENTER1); // DATA_LFSR   -> DATA_LFSR

    // 2. Indirect timeout path (Spec Section 6.3): _MBINIT_REPAIRVAL -> _TRAINERROR -> _RESET -> _MBINIT_REPAIRVAL
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .tr(1'b1));
    drive_cycles(2, .state(_TRAINERROR), .valid(1'b0));
    drive_cycle(.state(_RESET), .valid(1'b1));
    drive_cycle(.state(_RESET), .valid(1'b0));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 2); // Must stay unarmed

    finish_drain();
  endtask
endclass

`endif // EG_CROSS_STATE_ARM_LEAK_SEQ_SVH
