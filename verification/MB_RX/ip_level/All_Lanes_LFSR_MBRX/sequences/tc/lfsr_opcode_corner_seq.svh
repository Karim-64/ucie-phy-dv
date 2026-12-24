`ifndef LFSR_OPCODE_CORNER_SEQ_SVH
`define LFSR_OPCODE_CORNER_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 5 Sequence: State Transitions, Zero-Gap Opcode Changes & Corners
//  Covers verification plan:
//    - TC-13 / TC-14 / TC-15: Rapid 1-cycle idle transitions -> LINKSPEED 4K
//      -> LINKINIT -> ACTIVE -> PHYRETRAIN -> ACTIVE -> TRAINERROR -> RESET -> ACTIVE
//    - TC-19: Zero-gap mid-stream Opcode_Synch change while EN=1 -> High Bug #2A
//    - Boundary #1: Zero-gap Opcode_Synch change at exact UI 4095 & UI 4096
//    - Boundary #2: Single-cycle EN=0, SEL_3=1 reseed after ACTIVE burst
//    - TC-23: Mid-stream SEL_3 toggle while EN=1 constant (cycles 5, 12, 27, 40)
//    - TC-24 & TC-25: Full 32-value Opcode_Synch sweep (0..31 incl. non-LFSR &
//      reserved encodings) across both EN=0/1 and SEL_3=0/1
// ---------------------------------------------------------------------------
class lfsr_opcode_corner_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_opcode_corner_seq)

  static const LTSM_states RAPID_BRINGUP [0:7] = '{
    _RESET, _SBINIT, _MBINIT_PARAM, _MBINIT_CAL,
    _MBINIT_REPAIRMB, _MBTRAIN_VALVREF, _MBTRAIN_DATAVREF, _MBTRAIN_LINKSPEED
  };

  function new(string name = "lfsr_opcode_corner_seq");
    super.new(name);
  endfunction

  task body();
    // ---- TC-15 + TC-13 + TC-14: Full UCIe bring-up, handoff & recovery ----
    do_reset(3, 1, _RESET);
    foreach (RAPID_BRINGUP[i])
      drive_rand_item(1'b1, RAPID_BRINGUP[i], 1'b0, 1'b0);

    // Single-cycle settling on LINKSPEED -> 4096 UIs -> LINKINIT -> ACTIVE
    do_burst(_MBTRAIN_LINKSPEED, 1'b1, 1'b1, 4096, 0, 1'b1, 16'h0000);
    do_burst(_LINKINIT,          1'b0, 1'b0, 5);
    do_burst(_ACTIVE,            1'b1, 1'b0, 256, 1);

    // PHYRETRAIN and TRAINERROR -> RESET recovery back into ACTIVE
    do_burst(_PHYRETRAIN, 1'b0, 1'b0, 5);
    do_burst(_ACTIVE,     1'b1, 1'b0, 256, 1);
    do_burst(_TRAINERROR, 1'b0, 1'b0, 3);
    do_burst(_RESET,      1'b0, 1'b0, 3);
    do_burst(_ACTIVE,     1'b1, 1'b0, 256, 1);

    // ---- TC-19: Zero-gap mid-stream Opcode_Synch change with EN=1 (High Bug #2A) ----
    do_reset(3, 1, _RESET);
    do_burst(_MBTRAIN_LINKSPEED, 1'b1, 1'b1, 3, 1);
    do_burst(_ACTIVE,            1'b1, 1'b0, 32, 0);

    do_reset(3, 1, _RESET);
    do_burst(_MBTRAIN_DATAVREF,         1'b1, 1'b1, 3, 1);
    do_burst(_MBTRAIN_DATATRAINCENTER1, 1'b1, 1'b1, 32, 0);

    // ---- Boundary #1: Zero-gap Opcode_Synch change at UI 4095 & UI 4096 ----
    do_reset(3, 1, _RESET);
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 4095, 1, 1'b1, 16'h0000);
    do_burst(_ACTIVE,           1'b1, 1'b0, 32,   0);

    do_reset(3, 1, _RESET);
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 4096, 1, 1'b1, 16'h0000);
    do_burst(_ACTIVE,           1'b1, 1'b0, 32,   0);

    // ---- Boundary #2: Single-cycle EN=0, SEL_3=1 reseed after ACTIVE burst ----
    do_reset(3, 1, _RESET);
    do_burst(_ACTIVE, 1'b1, 1'b0, 32, 1);
    drive_rand_item(1'b1, _ACTIVE, 1'b0, 1'b1);
    do_burst(_ACTIVE, 1'b1, 1'b0, 32, 0);

    // ---- TC-23: Mid-stream SEL_3 toggle while EN=1 constant ----
    do_reset(3, 1, _RESET);
    drive_item(1'b1, _ACTIVE, 1'b0, 1'b0, 16'h0000);
    begin
      bit cur_sel3 = 1'b0;
      for (int unsigned i = 0; i < 64; i++) begin
        if (i == 5 || i == 12 || i == 27 || i == 40)
          cur_sel3 = ~cur_sel3;
        drive_rand_item(1'b1, _ACTIVE, 1'b1, cur_sel3);
      end
    end

    // ---- TC-24 & TC-25: Full 32-value Opcode_Synch sweep (0..31) across all 4 modes ----
    do_reset(3, 1, _RESET);
    for (int unsigned op = 0; op < 32; op++) begin
      LTSM_states op_e = LTSM_states'(op[4:0]);
      // Exercise EN=0 with SEL_3=0 & SEL_3=1, then EN=1 with SEL_3=0 & SEL_3=1
      drive_item(1'b1, op_e, 1'b0, 1'b0, $urandom());
      drive_item(1'b1, op_e, 1'b0, 1'b1, $urandom());
      for (int unsigned c = 0; c < 16; c++)
        drive_item(1'b1, op_e, 1'b1, 1'b0, $urandom());
      for (int unsigned c = 0; c < 16; c++)
        drive_item(1'b1, op_e, 1'b1, 1'b1, $urandom());
    end
  endtask
endclass

`endif // LFSR_OPCODE_CORNER_SEQ_SVH
