`ifndef EG_CROSS_DOMAIN_TERM_SEQ_SVH
`define EG_CROSS_DOMAIN_TERM_SEQ_SVH

// Cross-Domain Spurious Termination Pulses & Same-Cycle Test_Resp + Termination Collision
class eg_cross_domain_term_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_cross_domain_term_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_cross_domain_term_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] data_states[2] = '{_MBINIT_REVERSALMB, _MBTRAIN_DATAVREF};
    logic [4:0] reps[3]        = '{_MBINIT_REPAIRVAL, _MBINIT_REVERSALMB, _MBTRAIN_DATAVREF};

    send_reset(reset_cycles);

    // Comparison_Done=1 mid-window in VALID_TRAIN and _ACTIVE -> must be ignored!
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    drive_cycles(4, .state(_MBINIT_REPAIRVAL), .valid(1'b1));
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .cd(1'b1)); // spurious Comparison_Done
    drive_cycles(3, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .ds(1'b1)); // real completion
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));

    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b1));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .cd(1'b1));           // spurious Comparison_Done
    drive_cycles(3, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Detec_succ=1 & Valid_Frame_Error=1 mid-window in PER_LANE_ID & DATA_LFSR -> ignored!
    foreach (data_states[idx]) begin
      logic [4:0] st = data_states[idx];
      drive_cycles(1, .state(st), .valid(1'b0));
      arm_bringup(st, 2);
      drive_cycles(4, .state(st), .valid(1'b1));
      drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));              // spurious Detec_succ
      drive_cycles(3, .state(st), .valid(1'b0));
      drive_cycles(4, .state(st), .valid(1'b1));
      drive_cycle(.state(st), .valid(1'b0), .vfe(1'b1));             // spurious Valid_Frame_Error
      drive_cycles(3, .state(st), .valid(1'b0));
      drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));              // real completion
      drive_cycles(1, .state(st), .valid(1'b0));
    end

    // Simultaneous Detec_succ=1 AND Valid_Frame_Error=1 in VALID_TRAIN & _ACTIVE (idle + B2B)
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    send_valid_frames(_MBINIT_REPAIRVAL, 1);
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .vfe(1'b1), .ds(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));

    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 2);
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .vfe(1'b1), .ds(1'b1)); // idle end
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 2);
    drive_cycle(.state(_ACTIVE), .valid(1'b1), .vfe(1'b1), .ds(1'b1)); // B2B rollover
    drive_cycles(3, .state(_ACTIVE), .valid(1'b1));
    drive_cycles(4, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Same-cycle Test_Resp=1 + relevant termination -> termination wins (disarms!)
    foreach (reps[idx]) begin
      logic [4:0] st = reps[idx];
      drive_cycles(1, .state(st), .valid(1'b0));
      arm_bringup(st, 2);
      send_valid_frames(st, 1);
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .tr(1'b1), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .tr(1'b1), .cd(1'b1));
      send_valid_frames(st, 1); // must stay unarmed (enables = 0)

      // Termination while armed-but-idle (Chunk_Marker=0, Test_Resp_latched=1) -> disarms!
      arm_bringup(st, 2);
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      send_valid_frames(st, 1); // must stay unarmed
    end

    finish_drain();
  endtask
endclass

`endif // EG_CROSS_DOMAIN_TERM_SEQ_SVH
