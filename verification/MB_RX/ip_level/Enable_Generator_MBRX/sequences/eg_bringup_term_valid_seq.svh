`ifndef EG_BRINGUP_TERM_VALID_SEQ_SVH
`define EG_BRINGUP_TERM_VALID_SEQ_SVH

// Bring-Up Completion + Simultaneous Valid Rising Edge (No Zero-Gap B2B in Bring-Up)
class eg_bringup_term_valid_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_bringup_term_valid_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_bringup_term_valid_seq");
    super.new(name);
  endfunction

  task check_no_rollover(logic [4:0] st, bit use_error = 1'b0);
    drive_cycles(1, .state(st), .valid(1'b0));
    arm_bringup(st, 2);
    send_valid_frames(st, 2); // T0..T15
    // T16: simultaneous termination pulse + Valid 0->1 -> must close & disarm (no rollover!)
    if (is_valid_train_state(st))
      drive_cycle(.state(st), .valid(1'b1), .vfe(use_error), .ds(!use_error));
    else
      drive_cycle(.state(st), .valid(1'b1), .cd(1'b1));
    drive_cycles(3, .state(st), .valid(1'b1)); // T17..T19: enables stay 0
    drive_cycles(4, .state(st), .valid(1'b0)); // T20..T23: enables stay 0
    // T24+: arm while idle -> confirms Chunk_Marker was NOT latched on T16
    arm_bringup(st, 3);
  endtask

  virtual task body();
    send_reset(reset_cycles);

    check_no_rollover(_MBINIT_REPAIRVAL, .use_error(1'b0)); // Detec_succ
    check_no_rollover(_MBINIT_REPAIRVAL, .use_error(1'b1)); // Valid_Frame_Error
    check_no_rollover(_MBINIT_REPAIRMB);                    // Comparison_Done
    check_no_rollover(_MBTRAIN_LINKSPEED);                  // Comparison_Done

    finish_drain();
  endtask
endclass

`endif // EG_BRINGUP_TERM_VALID_SEQ_SVH
