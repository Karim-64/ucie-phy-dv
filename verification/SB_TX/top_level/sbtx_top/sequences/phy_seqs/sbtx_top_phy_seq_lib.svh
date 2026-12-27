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
    drive_phy_idle(cycles);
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
  rand logic [DATA_WIDTH-1:0] hdr_word   = 64'hAAAA_BBBB_CCCC_DDDD;
  rand logic [DATA_WIDTH-1:0] data_word  = 64'h1111_2222_3333_4444;
  rand int unsigned           idle_after = 0;

  function new(string name = "sbtx_phy_send_msg_seq");
    super.new(name);
  endfunction

  virtual task body();
    drive_phy_item(.rst_n(1'b1), .en(1'b1), .data_marker(is_2p), .data('0), .rand_data(1'b0)); 
    drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(is_2p), .data(hdr_word), .rand_data(1'b0)); 
    if(is_2p)
      drive_phy_item(.rst_n(1'b1), .en(1'b0), .data_marker(1'b0), .data(data_word), .rand_data(1'b0));

    repeat(idle_after) 
      drive_phy_idle();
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
  int unsigned min_gap       = 0;
  int unsigned max_gap       = 3;

  function new(string name = "sbtx_phy_burst_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat(num_msgs) begin
      sbtx_phy_send_msg_seq seq = sbtx_phy_send_msg_seq::type_id::create("seq");
      assert(
        seq.randomize()with
        {
          is_2p dist {1:= local::two_phase_pct, 0:=100-local::two_phase_pct};
          idle_after inside {[local::min_gap : local::max_gap]};
        }
      );
      seq.start(m_sequencer);
    end
  endtask
endclass

`endif // SBTX_TOP_PHY_SEQ_LIB_SVH
