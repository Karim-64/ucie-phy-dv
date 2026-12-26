`ifndef SBTX_TOP_UIRB_SEQ_LIB_SVH
`define SBTX_TOP_UIRB_SEQ_LIB_SVH

// =============================================================================
// UIRB Reactive Slave LEGO-Block Sequence Library (runs on decoder_uirb_seqr)
// =============================================================================
// Two small, reusable building blocks in the LCLK domain:
//   1. sbtx_uirb_idle_seq   : Drive N idle cycles at t=0 (when test has no Local RARs)
//   2. sbtx_uirb_daemon_seq : Background reactive responder with configurable delay & stall
//
// Both inherit drive_uirb_idle() & drive_uirb_item() from Decoder_SBTX_uirb_base_seq.
// =============================================================================

// -----------------------------------------------------------------------------
// LEGO Block 1: sbtx_uirb_idle_seq
// -----------------------------------------------------------------------------
// Covers: Tests with zero Local RARs (e.g., SBINIT-only or PHY-only tests).
// -----------------------------------------------------------------------------
class sbtx_uirb_idle_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(sbtx_uirb_idle_seq)

  rand int unsigned cycles = 2;

  function new(string name = "sbtx_uirb_idle_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Reset register-space history: Decoder_SBTX_uirb_sequence_item::reset_history();
    // TODO 2: Drive initial idle cycles without blocking on monitor:
    //         drive_uirb_idle(.cycles(cycles), .wait_mon(1'b0));
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 2: sbtx_uirb_daemon_seq
// -----------------------------------------------------------------------------
// Covers: F10, F17, F18 (randomized Local RAR latency), and F20 (flip `stall_enable = 1`
//         to hold UIRB_Done = 0 while filling Sync FIFO, then flip `stall_enable = 0`!).
// Launch in `fork ... join_none` inside run_phase so it stays alive through drain.
// -----------------------------------------------------------------------------
class sbtx_uirb_daemon_seq extends Decoder_SBTX_uirb_base_seq;
  `uvm_object_utils(sbtx_uirb_daemon_seq)

  int unsigned min_delay    = 1;
  int unsigned max_delay    = 5;
  bit          stall_enable = 1'b0; // When 1, force uirb_done == 0 (for F20 Sync FIFO fill)

  function new(string name = "sbtx_uirb_daemon_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Reset static history & drive 2 initial idle cycles (wait_mon = 1'b0).

    // TODO 2: `forever begin`
    //   a) `p_sequencer.seqr_fifo.get(mon_item);`
    //   b) Create `req = Decoder_SBTX_uirb_sequence_item::type_id::create("uirb_req");`
    //      Call `start_item(req);`
    //   c) Copy `mon_item.uirb_{be,wr_en,rd_en,addr,data}` into `req`
    //      (sanitize to 0 if `$isunknown(mon_item.uirb_rd_en) || $isunknown(mon_item.uirb_wr_en)`!).
    //   d) If (stall_enable):
    //        randomize `req` with `{ uirb_done == 1'b0; }`
    //      Else:
    //        randomize `req` with `{ done_delay inside {[local::min_delay : local::max_delay]}; }`
    //   e) Publish `p_sequencer.seqr_aport.write(req);` and call `finish_item(req);`
    // `end`
  endtask
endclass

`endif // SBTX_TOP_UIRB_SEQ_LIB_SVH
