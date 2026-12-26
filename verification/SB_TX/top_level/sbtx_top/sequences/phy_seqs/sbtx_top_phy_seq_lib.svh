`ifndef SBTX_TOP_PHY_SEQ_LIB_SVH
`define SBTX_TOP_PHY_SEQ_LIB_SVH

// =============================================================================
// Controller / PHY Agent LEGO-Block Sequence Library (runs on pe_phy_seqr)
// =============================================================================
// Three small, reusable building blocks in the LCLK domain:
//   1. sbtx_phy_idle_seq     : Drive N idle cycles (en = 0)
//   2. sbtx_phy_send_msg_seq : Send ONE 1-phase or 2-phase PHY message (directed or random)
//   3. sbtx_phy_burst_seq    : Send N randomized 1p/2p PHY messages with configurable gaps
//
// All three inherit drive_phy_item() & drive_phy_idle() from pe_sbtx_PHY_base_seq.
// =============================================================================

// -----------------------------------------------------------------------------
// LEGO Block 1: sbtx_phy_idle_seq
// -----------------------------------------------------------------------------
// Covers: Power-on bus init & trailing idle drain cycles.
// -----------------------------------------------------------------------------
class sbtx_phy_idle_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_phy_idle_seq)

  rand int unsigned cycles = 10;

  function new(string name = "sbtx_phy_idle_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Call drive_phy_idle(cycles);
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 2: sbtx_phy_send_msg_seq
// -----------------------------------------------------------------------------
// Covers: 1.4 (SBINIT_done handoff), F21 (directed 1p/2p), F22/F23 (collision),
//         and F28 (Ser_Done suppression on 2-phase header).
// -----------------------------------------------------------------------------
class sbtx_phy_send_msg_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_phy_send_msg_seq)

  rand bit                    is_2p      = 1'b0;
  rand logic [DATA_WIDTH-1:0] hdr_word   = 64'hCAFE_BABE_1234_5678;
  rand logic [DATA_WIDTH-1:0] data_word  = 64'hDEAD_BEEF_0000_0001;
  rand int unsigned           idle_after = 2;

  function new(string name = "sbtx_phy_send_msg_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Remember Priority_Encoder_SBTX has a 1-cycle grant latency, so hold
    //         the last word valid on the cycle after `en` drops!
    //   - If (!is_2p) [1-phase message]:
    //       Cycle 1: drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b0), .data(hdr_word), .rand_data(1'b0));
    //       Cycle 2: drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(hdr_word), .rand_data(1'b0));
    //   - Else [2-phase message]:
    //       Cycle 1: drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b1), .data(hdr_word),  .rand_data(1'b0));
    //       Cycle 2: drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(1'b0), .data(data_word), .rand_data(1'b0));
    //       Cycle 3: drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(data_word), .rand_data(1'b0));

    // TODO 2: If (idle_after > 0), call drive_phy_idle(idle_after);
  endtask
endclass


// -----------------------------------------------------------------------------
// LEGO Block 3: sbtx_phy_burst_seq
// -----------------------------------------------------------------------------
// Covers: F21 (1p/2p mix across LTSM states), F24 (credits), F30 (stress).
// -----------------------------------------------------------------------------
class sbtx_phy_burst_seq extends pe_sbtx_PHY_base_seq;
  `uvm_object_utils(sbtx_phy_burst_seq)

  int unsigned num_msgs      = 10;
  int unsigned two_phase_pct = 50; // 0..100% chance of 2-phase message
  int unsigned min_gap       = 2;
  int unsigned max_gap       = 6;

  function new(string name = "sbtx_phy_burst_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO 1: Loop `num_msgs` times:
    //   a) Create an `sbtx_phy_send_msg_seq` child sequence via type_id::create(...)
    //   b) Randomize it with `with {}` using:
    //        - `is_2p` weighted by `local::two_phase_pct` (handle 0 and >=100 cleanly!)
    //        - `idle_after inside {[local::min_gap : local::max_gap]}`
    //   c) Start it on `m_sequencer` (`msg_seq.start(m_sequencer);`)
    //      Notice how Block 3 reuses Block 2 directly — zero duplicated driving code!
  endtask
endclass

`endif // SBTX_TOP_PHY_SEQ_LIB_SVH
