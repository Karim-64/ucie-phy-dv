`ifndef SBTX_TOP_SBRX_SEQ_LIB_SVH
`define SBTX_TOP_SBRX_SEQ_LIB_SVH

// =============================================================================
// SBRX SBINIT Agent LEGO-Block Sequence Library (runs on sbrx_sbinit_seqr)
// =============================================================================
// Three small, reusable building blocks in the SBCLK domain:
//   1. sbtx_sbrx_reset_seq  : Assert & release SB_RST_n (optionally toggling Pattern_Detected)
//   2. sbtx_sbrx_hold_seq   : Hold Pattern_Detected (0 or 1) for N SBCLK cycles
//   3. sbtx_sbrx_detect_seq : Wait pre_wait_sbclk -> pulse Pattern_Detected -> wait Pattern_Done
//
// All three inherit drive_sbrx_sbinit_item() from sbtx_top_sbrx_sbinit_base_seq (1 SBCLK/call).
// =============================================================================

// -----------------------------------------------------------------------------
// LEGO Block 1: sbtx_sbrx_reset_seq
// -----------------------------------------------------------------------------
// Covers: Power-on SB_RST_n (all tests), F01 reset default, F02 async reset.
// -----------------------------------------------------------------------------
class sbtx_sbrx_reset_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_sbrx_reset_seq)

  rand int unsigned rst_cycles         = 3;
  rand int unsigned post_rst_cycles    = 2;
  rand bit          pat_det_during_rst = 1'b0; // 1'b1 for F01 active-input-during-reset

  function new(string name = "sbtx_sbrx_reset_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat (rst_cycles)
      drive_sbrx_sbinit_item(.SB_RST_n(1'b0), .Pattern_Detected(pat_det_during_rst));

    repeat (post_rst_cycles)
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 2: sbtx_sbrx_hold_seq
// -----------------------------------------------------------------------------
// Covers: 1.2b pre-asserted Pattern_Detected, 1.5/1.6 exact UI or OFF-window
//         offsets, and 1.8 (F05) 8-window timeout hold with Pattern_Detected = 0.
// -----------------------------------------------------------------------------
class sbtx_sbrx_hold_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_sbrx_hold_seq)

  rand bit          pattern_detected = 1'b0;
  rand int unsigned cycles           = 10;

  function new(string name = "sbtx_sbrx_hold_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat (cycles)
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(pattern_detected));
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 3: sbtx_sbrx_detect_seq
// -----------------------------------------------------------------------------
// Covers: 1.2 (4x tail), 1.2b (pre_wait=0), 1.5 (mid-burst), 1.6 (OFF-window),
//         and 1.9 (re-entry: just start this block a second time!).
// -----------------------------------------------------------------------------
class sbtx_sbrx_detect_seq extends sbtx_top_sbrx_sbinit_base_seq;
  `uvm_object_utils(sbtx_sbrx_detect_seq)

  rand int unsigned pre_wait_sbclk    = 3;    // e.g., bursts*96 or bursts*96 + bit_offset
  rand int unsigned pulse_sbclk       = 3;    // 1 for 1-cycle pulse, >=3 for sustained
  bit               wait_for_pat_done = 1'b1; // 1'b0 if caller doesn't expect Pattern_Done
  int unsigned      timeout_cycles    = 2000;

  // Output status for caller inspection
  bit               pat_done_seen;
  int unsigned      waited_cycles;

  function new(string name = "sbtx_sbrx_detect_seq");
    super.new(name);
  endfunction

  virtual task body();
    sbtx_top_sbrx_sbinit_sequence_item mon_item;
    pat_done_seen = 1'b0;
    waited_cycles = 0;

    repeat (pre_wait_sbclk)
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));

    repeat (pulse_sbclk)
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b1));

    if (!wait_for_pat_done)
      return;

    // Drain stale pulses before waiting (critical for 1.9 re-entry!)
    while (p_sequencer.seqr_fifo.try_get(mon_item)) ;

    while (!pat_done_seen && waited_cycles < timeout_cycles) begin
      drive_sbrx_sbinit_item(.SB_RST_n(1'b1), .Pattern_Detected(1'b0));
      while (p_sequencer.seqr_fifo.try_get(mon_item)) begin
        if (mon_item.Pattern_Done === 1'b1)
          pat_done_seen = 1'b1;
      end
      waited_cycles++;
    end

    if (!pat_done_seen)
      `uvm_error("SBRX_DETECT_SEQ",
        $sformatf("Timed out waiting for Pattern_Done after %0d SBCLK cycles", timeout_cycles))
    else
      `uvm_info("SBRX_DETECT_SEQ",
        $sformatf("Observed Pattern_Done after %0d SBCLK cycles", waited_cycles), UVM_LOW)
  endtask
endclass

`endif // SBTX_TOP_SBRX_SEQ_LIB_SVH
