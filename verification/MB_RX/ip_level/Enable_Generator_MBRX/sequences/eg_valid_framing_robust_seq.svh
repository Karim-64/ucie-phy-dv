`ifndef EG_VALID_FRAMING_ROBUST_SEQ_SVH
`define EG_VALID_FRAMING_ROBUST_SEQ_SVH

// Valid Edge-Detector & Framing Robustness (1-Cycle Pulse, Stuck-High, Bit-Flips, Multi-Cycle Test_Resp)
class eg_valid_framing_robust_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_valid_framing_robust_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_valid_framing_robust_seq");
    super.new(name);
  endfunction

  virtual task body();
    send_reset(reset_cycles);

    // 1-cycle Valid pulse followed by 20 low cycles in Bring-Up and _ACTIVE
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    arm_bringup(_MBINIT_REPAIRVAL, 2);
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b1));
    drive_cycles(20, .state(_MBINIT_REPAIRVAL), .valid(1'b0));
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));

    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b1));
    drive_cycles(20, .state(_ACTIVE), .valid(1'b0));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .ds(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Continuous Valid=1 stuck high across termination + 5 cycles, then drop & rise
    drive_cycles(10, .state(_ACTIVE), .valid(1'b1));
    drive_cycle(.state(_ACTIVE), .valid(1'b1), .ds(1'b1)); // Valid_Detected=0 -> drops to 0!
    drive_cycles(5, .state(_ACTIVE), .valid(1'b1));        // stays 0 while Valid remains 1
    drive_cycle(.state(_ACTIVE), .valid(1'b0));            // drop to 0
    run_active_chunk(.frames(2));                          // fresh 0->1 restarts cleanly
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    arm_bringup(_MBTRAIN_DATAVREF, 2);
    drive_cycles(10, .state(_MBTRAIN_DATAVREF), .valid(1'b1));
    drive_cycle(.state(_MBTRAIN_DATAVREF), .valid(1'b1), .cd(1'b1));
    drive_cycles(5, .state(_MBTRAIN_DATAVREF), .valid(1'b1));
    drive_cycle(.state(_MBTRAIN_DATAVREF), .valid(1'b0));

    // Mid-frame bit flips (10101010, 11001100) and UI0 flip (01110000)
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 1, .pattern(8'b1010_1010));
    send_valid_frames(_ACTIVE, 1, .pattern(8'b1100_1100));
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .vfe(1'b1));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));
    send_valid_frames(_ACTIVE, 1, .pattern(8'b0111_0000)); // UI0=0 -> locks on T1
    drive_cycle(.state(_ACTIVE), .valid(1'b0), .vfe(1'b1));

    arm_bringup(_MBINIT_REPAIRVAL, 2);
    send_valid_frames(_MBINIT_REPAIRVAL, 1, .pattern(8'b1010_1010));
    send_valid_frames(_MBINIT_REPAIRVAL, 1, .pattern(8'b0111_0000));
    drive_cycle(.state(_MBINIT_REPAIRVAL), .valid(1'b0), .vfe(1'b1));
    drive_cycles(1, .state(_MBINIT_REPAIRVAL), .valid(1'b0));

    // 4-cycle Test_Resp=1 while idle + redundant mid-window Test_Resp=1 -> clean disarm on T_end
    drive_cycles(1, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    drive_cycles(4, .state(_MBTRAIN_DATAVREF), .valid(1'b0), .tr(1'b1));
    drive_cycles(2, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    drive_cycles(4, .state(_MBTRAIN_DATAVREF), .valid(1'b1));
    drive_cycle(.state(_MBTRAIN_DATAVREF), .valid(1'b0), .tr(1'b1)); // redundant mid-window Test_Resp
    drive_cycles(3, .state(_MBTRAIN_DATAVREF), .valid(1'b0));
    drive_cycle(.state(_MBTRAIN_DATAVREF), .valid(1'b0), .cd(1'b1)); // disarms cleanly
    send_valid_frames(_MBTRAIN_DATAVREF, 1);                         // verify disarmed

    finish_drain();
  endtask
endclass

`endif // EG_VALID_FRAMING_ROBUST_SEQ_SVH
