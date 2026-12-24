`ifndef LFSR_BYPASS_SEQ_SVH
`define LFSR_BYPASS_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 2 Sequence: Transparent Bypass Verification (EN = 0, SEL_3 = 0 & 1)
//  Covers verification plan:
//    - TC-03: Transparent bypass (EN=0, SEL_3=0) across MBINIT & ACTIVE with
//             corners (0000/FFFF/5555/AAAA/A5A5/5A5A), walking-1/0, random,
//             plus post-bypass ACTIVE check proving LFSR stayed frozen at UI 0
//    - TC-04 / TC-21: Transparent bypass under EN=0, SEL_3=1 across MBINIT,
//             MBTRAIN.DATAVREF, and ACTIVE -> catches Medium Bug #3
// ---------------------------------------------------------------------------
class lfsr_bypass_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_bypass_seq)

  rand int unsigned rand_cycles_per_state;
  constraint c_defaults { soft rand_cycles_per_state == 60; }

  static const LTSM_states BYPASS_STATES [0:3] = '{
    _MBINIT_REVERSALMB, _MBINIT_REPAIRMB, _MBTRAIN_DATAVREF, _ACTIVE
  };

  static const logic [NUM_LANES-1:0] CORNERS [0:5] = '{
    16'h0000, 16'hFFFF, 16'h5555, 16'hAAAA, 16'hA5A5, 16'h5A5A
  };

  function new(string name = "lfsr_bypass_seq");
    super.new(name);
  endfunction

  task run_bypass_sweep(input LTSM_states op, input bit sel_3);
    // Extreme corners (explicitly closes 0000/FFFF/5555/AAAA cross bins)
    foreach (CORNERS[c])
      drive_item(1'b1, op, 1'b0, sel_3, CORNERS[c]);

    // Walking-1 and walking-0 across all 16 lanes (lane isolation)
    for (int i = 0; i < NUM_LANES; i++)
      drive_item(1'b1, op, 1'b0, sel_3, (16'h0001 << i));
    for (int i = 0; i < NUM_LANES; i++)
      drive_item(1'b1, op, 1'b0, sel_3, ~(16'h0001 << i));

    // Randomized bypass vectors
    do_burst(op, 1'b0, sel_3, rand_cycles_per_state);
  endtask

  task body();
    // ---- TC-03: EN = 0, SEL_3 = 0 across all bypass states ----
    do_reset(3, 1, _RESET);
    foreach (BYPASS_STATES[i])
      run_bypass_sweep(BYPASS_STATES[i], 1'b0);

    // Verify LFSR remained at UI 0 throughout ACTIVE EN=0, SEL_3=0 bypass
    do_burst(_ACTIVE, 1'b1, 1'b0, 16);

    // ---- TC-04 & TC-21: EN = 0, SEL_3 = 1 across all bypass states (Medium Bug #3) ----
    do_reset(3, 1, _RESET);
    foreach (BYPASS_STATES[i])
      run_bypass_sweep(BYPASS_STATES[i], 1'b1);

    // Verify LFSR starts cleanly at UI 0 after EN=0, SEL_3=1
    do_burst(_ACTIVE, 1'b1, 1'b0, 16);
  endtask
endclass

`endif // LFSR_BYPASS_SEQ_SVH
