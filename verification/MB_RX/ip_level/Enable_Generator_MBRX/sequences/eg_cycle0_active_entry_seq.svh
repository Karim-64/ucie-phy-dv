`ifndef EG_CYCLE0_ACTIVE_ENTRY_SEQ_SVH
`define EG_CYCLE0_ACTIVE_ENTRY_SEQ_SVH

// Cycle-0 _ACTIVE Entry (Valid Rising on First Cycle of _ACTIVE) (Bug #5B)
class eg_cycle0_active_entry_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_cycle0_active_entry_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_cycle0_active_entry_seq");
    super.new(name);
  endfunction

  virtual task body();
    logic [2:0] widths[3] = '{3'b011, 3'b001, 3'b010};

    send_reset(reset_cycles);

    // _LINKINIT -> _ACTIVE on exact T0 with Valid rising, across all 3 legal widths
    foreach (widths[i]) begin
      logic [2:0]  wd = widths[i];
      int unsigned fr = (wd == 3'b011) ? 4 : 8;
      update_width(_LINKINIT, wd);
      drive_cycles(2, .state(_LINKINIT), .valid(1'b0), .wd(wd));
      run_active_chunk(.frames(fr), .wd(wd)); // First UI drives _ACTIVE + Valid=1 on T0
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(wd));
    end

    // _RESET -> _ACTIVE on T0 with Valid rising (width restored to 3'b011)
    drive_cycles(2, .state(_RESET), .valid(1'b0));
    run_active_chunk(.frames(4), .wd(3'b011));
    drive_cycles(1, .state(_ACTIVE), .valid(1'b0));

    // Illegal width (3'b100) Cycle-0 _ACTIVE entry -> suppressed cleanly
    update_width(_LINKINIT, 3'b100);
    drive_cycles(2, .state(_LINKINIT), .valid(1'b0), .wd(3'b100));
    send_valid_frames(_ACTIVE, 2, 3'b100);
    update_width(_LINKINIT, 3'b011);

    // Valid already 1 in _LINKINIT -> entering _ACTIVE has no rising edge until drop & rise
    drive_cycles(2, .state(_LINKINIT), .valid(1'b1));
    drive_cycles(2, .state(_ACTIVE),   .valid(1'b1)); // no rising edge -> enables stay 0
    drive_cycles(2, .state(_ACTIVE),   .valid(1'b0));
    run_active_chunk(.frames(4), .wd(3'b011));        // fresh 0->1 edge starts chunk

    finish_drain();
  endtask
endclass

`endif // EG_CYCLE0_ACTIVE_ENTRY_SEQ_SVH
