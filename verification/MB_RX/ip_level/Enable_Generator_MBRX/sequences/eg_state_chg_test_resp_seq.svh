`ifndef EG_STATE_CHG_TEST_RESP_SEQ_SVH
`define EG_STATE_CHG_TEST_RESP_SEQ_SVH

// Same-Cycle LTSM_State Change + Test_Resp = 1 Priority (Bug #5A / Spec Section 7)
class eg_state_chg_test_resp_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_state_chg_test_resp_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_state_chg_test_resp_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] targets[3] = '{_MBINIT_REPAIRVAL, _MBINIT_REVERSALMB, _MBTRAIN_DATAVREF};

    send_reset(reset_cycles);

    // _LINKINIT -> Bring-Up with simultaneous Test_Resp = 1 on T0 (Valid = 0), Valid = 1 on T1
    foreach (targets[i]) begin
      logic [4:0] st = targets[i];
      drive_cycles(2, .state(_LINKINIT), .valid(1'b0));
      drive_cycle(.state(st), .valid(1'b0), .tr(1'b1)); // T0: arms new state for T1+
      send_valid_frames(st, 2);                          // T1+: Valid rises -> enables assert immediately
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      drive_cycles(1, .state(st), .valid(1'b0));
    end

    // Armed State A -> State B with simultaneous Test_Resp = 1 AND Valid = 1 on T0
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 1);
    drive_cycle(.state(_MBINIT_REVERSALMB), .valid(1'b1), .tr(1'b1)); // T0: old arm cleared, enables=0, new arm latched
    drive_cycle(.state(_MBINIT_REVERSALMB), .valid(1'b0));            // T1: enables stay 0 (no pre-latch)
    send_valid_frames(_MBINIT_REVERSALMB, 1);                         // T2+: fresh edge starts window
    drive_cycle(.state(_MBINIT_REVERSALMB), .valid(1'b0), .cd(1'b1));
    drive_cycles(1, .state(_MBINIT_REVERSALMB), .valid(1'b0));

    // Bring-Up -> _TRAINERROR / _RESET with simultaneous Test_Resp = 1 -> must NOT arm
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    drive_cycle(.state(_TRAINERROR), .valid(1'b0), .tr(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 1);

    drive_cycle(.state(_RESET), .valid(1'b0), .tr(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    send_valid_frames(_MBINIT_REPAIRVAL, 1);

    finish_drain();
  endtask
endclass

`endif // EG_STATE_CHG_TEST_RESP_SEQ_SVH
