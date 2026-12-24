`ifndef LFSR_RESET_CTRL_SEQ_SVH
`define LFSR_RESET_CTRL_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 1 Sequence: Reset, Post-Reset Sync & Control Cross Matrix
//  Covers verification plan:
//    - TC-01: Power-on async reset & single-constant control sweep (all 8
//             {RST_n, EN, SEL_3} cross bins with random Data_In/Opcode_Synch)
//    - TC-02: Post-reset _RESET state with random EN/SEL_3 -> random non-reset
//             state with EN=0 -> 64-cycle SEL_3=1 pattern check
//    - TC-20: Post-RST_n non-zero Opcode_Synch + immediate EN=1 on T0
//             (MBTRAIN DATAVREF & ACTIVE) -> catches High Bug #2B
//    - TC-22: Unexpected async RST_n=0 mid-ACTIVE, mid-MBTRAIN, and 1-cycle
//             reset pulse recovery
// ---------------------------------------------------------------------------
class lfsr_reset_ctrl_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_reset_ctrl_seq)

  rand int unsigned ctrl_phase_cycles;
  rand LTSM_states  tc02_next_opcode;

  constraint c_defaults {
    soft ctrl_phase_cycles == 40;
    tc02_next_opcode       != _RESET;
  }

  function new(string name = "lfsr_reset_ctrl_seq");
    super.new(name);
  endfunction

  task body();
    // ---- TC-01: Strictly one constant control signal per phase ----
    for (int unsigned i = 0; i < ctrl_phase_cycles; i++) begin
      `uvm_do_with(req, { RST_n == 1'b0; })
      p_sequencer.seqr_aport.write(req);
    end
    for (int unsigned i = 0; i < ctrl_phase_cycles; i++) begin
      `uvm_do_with(req, { EN == 1'b0; })
      p_sequencer.seqr_aport.write(req);
    end
    for (int unsigned i = 0; i < ctrl_phase_cycles; i++) begin
      `uvm_do_with(req, { RST_n == 1'b1; })
      p_sequencer.seqr_aport.write(req);
    end

    // ---- TC-02: Post-reset clean start (_RESET random EN/SEL_3 -> random opcode -> 64 UIs) ----
    do_reset(3, 0, _RESET);
    for (int unsigned i = 0; i < 10; i++) begin
      `uvm_do_with(req, { RST_n == 1'b1; Opcode_Synch == _RESET; })
      p_sequencer.seqr_aport.write(req);
    end
    drive_rand_item(1'b1, tc02_next_opcode, 1'b0, 1'b0);
    do_burst(tc02_next_opcode, 1'b1, 1'b1, 64);

    // ---- TC-20: Post-RST_n non-zero Opcode_Synch + immediate EN=1 on T0 (High Bug #2B) ----
    do_reset(3, 0, _MBTRAIN_DATAVREF);
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 32);

    do_reset(3, 0, _ACTIVE);
    do_burst(_ACTIVE, 1'b1, 1'b0, 32);

    // ---- TC-22: Unexpected async RST_n=0 mid-ACTIVE, mid-MBTRAIN & 1-cycle pulse ----
    do_reset(3, 1, _RESET);
    do_burst(_ACTIVE, 1'b1, 1'b0, 45, 1);
    do_reset(3, 1, _ACTIVE);
    do_burst(_ACTIVE, 1'b1, 1'b0, 64);

    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 200, 1);
    do_reset(3, 1, _MBTRAIN_DATAVREF);
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 64);

    do_reset(1, 1, _ACTIVE);
    do_burst(_ACTIVE, 1'b1, 1'b0, 64);
  endtask
endclass

`endif // LFSR_RESET_CTRL_SEQ_SVH
