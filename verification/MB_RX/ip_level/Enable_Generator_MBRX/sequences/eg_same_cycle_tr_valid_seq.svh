`ifndef EG_SAME_CYCLE_TR_VALID_SEQ_SVH
`define EG_SAME_CYCLE_TR_VALID_SEQ_SVH

// Same-Cycle Test_Resp = 1 + Valid Rising Edge in Bring-Up States (Bug #1 / 1-Cycle Arming)
class eg_same_cycle_tr_valid_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_same_cycle_tr_valid_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_same_cycle_tr_valid_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [4:0] reps[3] = '{_MBINIT_REPAIRVAL, _MBINIT_REVERSALMB, _MBTRAIN_DATAVREF};

    send_reset(reset_cycles);

    foreach (reps[i]) begin
      logic [4:0] st = reps[i];

      // T0 Test_Resp=1 + Valid=1 -> T0..T7 enables stay 0 -> T8 Frame 1 starts window
      drive_cycles(2, .state(st), .valid(1'b0));
      drive_cycle(.state(st), .valid(1'b1), .tr(1'b1)); // T0: arms for T1+, enables=0, Chunk_Marker=0
      drive_cycles(3, .state(st), .valid(1'b1));        // T1..T3: no rising edge -> enables stay 0
      drive_cycles(4, .state(st), .valid(1'b0));        // T4..T7: enables stay 0
      send_valid_frames(st, 1);                         // T8..T15: fresh 0->1 edge starts window!
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      drive_cycles(2, .state(st), .valid(1'b0));

      // T0 Test_Resp=1 + Valid=1, T1 Valid=0 (enables=0), T2 Valid=1 starts window
      drive_cycle(.state(st), .valid(1'b1), .tr(1'b1)); // T0
      drive_cycle(.state(st), .valid(1'b0));            // T1: enables=0
      send_valid_frames(st, 1);                         // T2+: fresh 0->1 edge starts window!
      if (is_valid_train_state(st))
        drive_cycle(.state(st), .valid(1'b0), .ds(1'b1));
      else
        drive_cycle(.state(st), .valid(1'b0), .cd(1'b1));
      drive_cycles(2, .state(st), .valid(1'b0));
    end

    finish_drain();
  endtask
endclass

`endif // EG_SAME_CYCLE_TR_VALID_SEQ_SVH
