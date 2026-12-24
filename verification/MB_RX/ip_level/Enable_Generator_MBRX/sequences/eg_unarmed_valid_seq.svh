`ifndef EG_UNARMED_VALID_SEQ_SVH
`define EG_UNARMED_VALID_SEQ_SVH

// Unarmed Valid Assertion While Test_Resp = 0 in Bring-Up States (Bug #1)
class eg_unarmed_valid_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_unarmed_valid_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_unarmed_valid_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] reps[3] = '{_MBINIT_REPAIRVAL, _MBINIT_REPAIRMB, _MBTRAIN_DATAVREF};

    send_reset(reset_cycles);

    foreach (reps[i]) begin
      logic [4:0] st = reps[i];

      // Unarmed 1-cycle glitch & 8-UI burst -> idle -> later Test_Resp while idle -> legal burst
      drive_cycles(2, .state(st), .valid(1'b0));
      drive_cycle(.state(st), .valid(1'b1));            // 1-cycle glitch
      drive_cycles(2, .state(st), .valid(1'b0));
      send_valid_frames(st, 1);                         // full 8-UI unarmed burst
      drive_cycles(3, .state(st), .valid(1'b0));
      arm_bringup(st, 4);                               // Test_Resp=1 while Valid=0; enables must stay 0!
      send_valid_frames(st, 2);
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      drive_cycles(2, .state(st), .valid(1'b0));

      // Unarmed Valid stuck high across Test_Resp -> must wait for drop & fresh 0->1 edge
      drive_cycles(2, .state(st), .valid(1'b1));
      drive_cycle(.state(st), .valid(1'b1), .tr(1'b1));
      drive_cycles(3, .state(st), .valid(1'b1));
      drive_cycles(2, .state(st), .valid(1'b0));
      send_valid_frames(st, 1);                         // fresh 0->1 edge now starts window
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      drive_cycles(2, .state(st), .valid(1'b0));

      // Second burst after normal completion without re-arming -> later idle Test_Resp
      send_valid_frames(st, 1);                         // unarmed burst after disarm
      drive_cycles(2, .state(st), .valid(1'b0));
      arm_bringup(st, 3);                               // must stay 0 while idle
    end

    finish_drain();
  endtask
endclass

`endif // EG_UNARMED_VALID_SEQ_SVH
