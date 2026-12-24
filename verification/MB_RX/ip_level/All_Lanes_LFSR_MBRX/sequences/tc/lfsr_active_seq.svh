`ifndef LFSR_ACTIVE_SEQ_SVH
`define LFSR_ACTIVE_SEQ_SVH

// ---------------------------------------------------------------------------
//  Test 4 Sequence: ACTIVE Serial Descrambling, Idle Freeze & Long Burst
//  Covers verification plan:
//    - TC-09: x16 (32-UI) and x8 (64-UI) ACTIVE chunks across corner & random data
//    - TC-10: 10 consecutive ACTIVE chunks separated by 1..5 cycle EN=0 idle gaps
//             proving LFSR freeze with zero phase slip
//    - TC-11: Continuous 8192-UI ACTIVE burst proving no erroneous 4K wrap
//    - TC-12: Single-bit and multi-lane bit-flips injected mid-burst confirming
//             additive independence (zero error multiplication)
// ---------------------------------------------------------------------------
class lfsr_active_seq extends All_Lanes_LFSR_MBRX_base_sequence;
  `uvm_object_utils(lfsr_active_seq)

  static const logic [NUM_LANES-1:0] CORNERS [0:3] = '{
    16'h0000, 16'hFFFF, 16'h5555, 16'hAAAA
  };
  static const int unsigned GAPS [0:4] = '{1, 2, 3, 4, 5};

  function new(string name = "lfsr_active_seq");
    super.new(name);
  endfunction

  task body();
    do_reset(3, 1, _RESET);
    drive_item(1'b1, _ACTIVE, 1'b0, 1'b0, 16'h0000);

    // ---- TC-09: 32-UI (x16) and 64-UI (x8) chunks across corners + random ----
    foreach (CORNERS[c]) begin
      do_burst(_ACTIVE, 1'b1, 1'b0, 32, 0, 1'b1, CORNERS[c]);
      do_burst(_ACTIVE, 1'b1, 1'b0, 64, 0, 1'b1, CORNERS[c]);
    end
    do_burst(_ACTIVE, 1'b1, 1'b0, 32);
    do_burst(_ACTIVE, 1'b1, 1'b0, 64);

    // ---- TC-10: 10 chunks separated by 1..5 cycle EN=0 idle-gap freezes ----
    for (int unsigned chunk = 0; chunk < 10; chunk++) begin
      int unsigned chunk_len = (chunk % 2 == 0) ? 32 : 64;
      do_burst(_ACTIVE, 1'b1, 1'b0, chunk_len);
      do_burst(_ACTIVE, 1'b0, 1'b0, GAPS[chunk % 5]);
    end

    // ---- TC-12: Mid-burst bit-flip injection (cycles 10, 50, 100) ----
    do_reset(3, 1, _RESET);
    drive_item(1'b1, _ACTIVE, 1'b0, 1'b0, 16'h0000);
    for (int unsigned i = 0; i < 160; i++) begin
      logic [NUM_LANES-1:0] din = {i[7:0], ~i[7:0]};
      if (i == 10)       din ^= 16'h0001;
      else if (i == 50)  din ^= 16'h00F0;
      else if (i == 100) din ^= 16'hA501;
      drive_item(1'b1, _ACTIVE, 1'b1, 1'b0, din);
    end

    // ---- TC-11: Continuous 8192-UI zero-gap ACTIVE burst (> 4096 UIs) ----
    do_reset(3, 1, _RESET);
    do_burst(_ACTIVE, 1'b1, 1'b0, 8192, 1);
  endtask
endclass

`endif // LFSR_ACTIVE_SEQ_SVH
