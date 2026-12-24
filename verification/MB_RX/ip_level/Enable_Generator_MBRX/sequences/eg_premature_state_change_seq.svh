`ifndef EG_PREMATURE_STATE_CHANGE_SEQ_SVH
`define EG_PREMATURE_STATE_CHANGE_SEQ_SVH

// Premature LTSM_State Change Before Termination Pulse (Bugs #2 & #5C)
class eg_premature_state_change_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_premature_state_change_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_premature_state_change_seq");
    super.new(name);
  endfunction

  virtual task body();
    send_reset(reset_cycles);

    // 1. Bring-Up -> Bring-Up (different category): abort on Valid=1 and on Valid=0
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    drive_cycles(2, .state(_MBINIT_REPAIRVAL), .valid(1'b1)); // mid-window Valid=1
    drive_cycles(2, .state(_MBINIT_REVERSALMB), .valid(1'b0)); // immediate teardown
    send_valid_frames(_MBINIT_REVERSALMB, 2);                  // unarmed -> enables stay 0

    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    drive_cycles(4, .state(_MBINIT_REPAIRVAL), .valid(1'b1));
    drive_cycles(2, .state(_MBINIT_REPAIRVAL), .valid(1'b0)); // mid-window Valid=0
    drive_cycles(2, .state(_MBINIT_REVERSALMB), .valid(1'b0));
    send_valid_frames(_MBINIT_REVERSALMB, 1);

    // 2. Bring-Up -> Bring-Up (same category: DATA_LFSR -> DATA_LFSR)
    drive_cycles(1, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    arm_bringup(_MBTRAIN_DATAVREF, 2);
    drive_cycles(4, .state(_MBTRAIN_DATAVREF), .valid(1'b1));
    drive_cycles(2, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    drive_cycles(2, .state(_MBTRAIN_DATATRAINCENTER1), .valid(1'b0));
    send_valid_frames(_MBTRAIN_DATATRAINCENTER1, 2);

    // 3. Bring-Up -> _TRAINERROR -> Bring-Up
    drive_cycles(1, .state(_MBINIT_REVERSALMB), .valid(1'b0));
    arm_bringup(_MBINIT_REVERSALMB, 2);
    send_valid_frames(_MBINIT_REVERSALMB, 1);
    drive_cycles(2, .state(_TRAINERROR), .valid(1'b0));
    drive_cycles(1, .state(_MBINIT_REPAIRMB), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRMB, 1);

    // 4. _ACTIVE -> Bring-Up mid-chunk
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 1);
    drive_cycles(2, .state(_MBTRAIN_LINKSPEED), .valid(1'b0));
    send_valid_frames(_MBTRAIN_LINKSPEED, 1);

    finish_drain();
  endtask
endclass

`endif // EG_PREMATURE_STATE_CHANGE_SEQ_SVH
