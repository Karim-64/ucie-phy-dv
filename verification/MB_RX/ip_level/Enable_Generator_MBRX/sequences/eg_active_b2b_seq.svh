`ifndef EG_ACTIVE_B2B_SEQ_SVH
`define EG_ACTIVE_B2B_SEQ_SVH

// Back-to-Back _ACTIVE Chunks (Zero-Gap B2B & Gapped, Clean & Errored, x16 & x8) (Bug #3, Hazard #6)
class eg_active_b2b_seq extends Enable_Generator_MBRX_base_sequence;
  `uvm_object_utils(eg_active_b2b_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  function new(string name = "eg_active_b2b_seq");
    super.new(name);
  endfunction

  // Send the remaining 7 UIs of Frame 0 after UI 0 was already driven on the B2B boundary, plus remaining frames
  task send_b2b_continuation_chunk(
    int unsigned frames,
    bit          use_error,
    logic [2:0]  wd,
    bit          b2b_next
  );
    drive_cycles(3, .state(_ACTIVE), .valid(1'b1), .wd(wd)); // UI 1..3
    drive_cycles(4, .state(_ACTIVE), .valid(1'b0), .wd(wd)); // UI 4..7
    if (frames > 1)
      send_valid_frames(_ACTIVE, frames - 1, wd);
    drive_cycle(.state(_ACTIVE), .valid(b2b_next), .wd(wd), .vfe(use_error), .ds(!use_error));
  endtask

  virtual task body();
    logic [2:0] widths[3] = '{3'b011, 3'b001, 3'b010};

    send_reset(reset_cycles);

    foreach (widths[i]) begin
      logic [2:0]  wd = widths[i];
      int unsigned fr = (wd == 3'b011) ? 4 : 8;

      update_width(_LINKINIT, wd);
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(wd));

      // Zero-gap B2B clean -> clean -> clean (3 chunks)
      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b1));
      send_b2b_continuation_chunk(fr, 1'b0, wd, 1'b1);
      send_b2b_continuation_chunk(fr, 1'b0, wd, 1'b0);
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(wd));

      // Zero-gap B2B errored -> clean, then clean -> errored
      run_active_chunk(.frames(fr), .use_error(1'b1), .wd(wd), .b2b_next(1'b1));
      send_b2b_continuation_chunk(fr, 1'b0, wd, 1'b0);
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(wd));

      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b1));
      send_b2b_continuation_chunk(fr, 1'b1, wd, 1'b0);
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(wd));

      // Gapped B2B with 1-cycle, 2-cycle, and 3-cycle gaps
      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b0)); // T_end (Valid=0) -> 1-cycle gap
      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b0));
      drive_cycles(1, .state(_ACTIVE), .valid(1'b0), .wd(wd));                   // +1 idle -> 2-cycle gap
      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b0));
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(wd));                   // +2 idle -> 3-cycle gap
      run_active_chunk(.frames(fr), .use_error(1'b0), .wd(wd), .b2b_next(1'b0));
      drive_cycles(2, .state(_ACTIVE), .valid(1'b0), .wd(wd));
    end

    finish_drain();
  endtask
endclass

`endif // EG_ACTIVE_B2B_SEQ_SVH
