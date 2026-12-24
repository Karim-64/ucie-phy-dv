`ifndef LFSR_MBTRAIN_4K_SEQ_SVH
`define LFSR_MBTRAIN_4K_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 3 Sequence: MBTRAIN 4K-UI Pattern Generation & Same-State Reseed
//  Covers verification plan:
//    - TC-05 & TC-06: Full 4096-UI polynomial proof & modulo-8 lane mirroring
//                     (Data_In = 0 in _MBTRAIN_DATAVREF)
//    - TC-07: Data_In insensitivity in pattern mode (random/corner Data_In
//             across 4096 UIs in _MBTRAIN_DATATRAINCENTER1)
//    - TC-08: All 6 UCIe MBTRAIN LFSR states full 4096-UI sweep
//    - TC-16: Same-state back-to-back 4K tests (gapped, 5-cycle EN=0) -> High Bug #1
//    - TC-17: Same-state back-to-back 4K tests (zero-gap, 8192 UIs)   -> High Bug #1
//    - TC-18: Same-state mid-test abort (137 UIs -> EN=0 -> 4096 UIs) -> High Bug #1
// ---------------------------------------------------------------------------
class lfsr_mbtrain_4k_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_mbtrain_4k_seq)

  function new(string name = "lfsr_mbtrain_4k_seq");
    super.new(name);
  endfunction

  task body();
    do_reset(3, 1, _RESET);

    // ---- TC-05 & TC-06: Full 4096-UI DATAVREF with Data_In = 16'h0000 ----
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 4096, 1, 1'b1, 16'h0000);

    // ---- TC-16: Same-state gapped 2nd 4K test in DATAVREF (High Bug #1) ----
    do_burst(_MBTRAIN_DATAVREF, 1'b0, 1'b0, 5);
    do_burst(_MBTRAIN_DATAVREF, 1'b1, 1'b1, 4096, 0, 1'b1, 16'h0000);

    // ---- TC-07 & TC-17: DATATRAINCENTER1 8192-UI zero-gap + aggressive Data_In ----
    // (First 4096 UIs prove Data_In insensitivity; UIs 4096..8191 catch High Bug #1)
    do_burst(_MBTRAIN_DATATRAINCENTER1, 1'b1, 1'b1, 8192, 1);

    // ---- TC-08 (remaining 4 MBTRAIN states) + TC-18 (abort & retry in RXDESKEW) ----
    do_burst(_MBTRAIN_DATATRAINVREF, 1'b1, 1'b1, 4096, 1, 1'b1, 16'h0000);

    // TC-18: Mid-test abort after 137 UIs -> 3-cycle EN=0 gap -> full 4096-UI retry
    do_burst(_MBTRAIN_RXDESKEW, 1'b1, 1'b1, 137, 1, 1'b1, 16'h0000);
    do_burst(_MBTRAIN_RXDESKEW, 1'b0, 1'b0, 3);
    do_burst(_MBTRAIN_RXDESKEW, 1'b1, 1'b1, 4096, 0, 1'b1, 16'h0000);

    do_burst(_MBTRAIN_DATATRAINCENTER2, 1'b1, 1'b1, 4096, 1, 1'b1, 16'h0000);
    do_burst(_MBTRAIN_LINKSPEED,        1'b1, 1'b1, 4096, 1, 1'b1, 16'h0000);
  endtask
endclass

`endif // LFSR_MBTRAIN_4K_SEQ_SVH
