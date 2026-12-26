`ifndef MBRX_TOP_VSEQ_CFG_SVH
`define MBRX_TOP_VSEQ_CFG_SVH

// =============================================================================
// Per-Lane ID (Section 4.1) per-lane pattern modes
//   Maps directly to TC_RVAL_01..TC_RVAL_07 streak cases + TC_PLID_02 shifted IDs
// =============================================================================
typedef enum {
  PLID_PAT_ALL_PASS,             // All 128 iterations clean (PASS)
  PLID_PAT_EXACT_16_EARLY,       // Exactly 16 clean iters [0..15], rest corrupted (PASS)
  PLID_PAT_EXACT_16_MID,         // Exactly 16 clean iters [40..55], rest corrupted (PASS)
  PLID_PAT_EXACT_16_LATE,        // Exactly 16 clean iters [112..127] (exact boundary) (PASS)
  PLID_PAT_NON_CONS_16,          // 15 clean + 1 error + 15 clean (total 30, max streak 15) (FAIL)
  PLID_PAT_15_CONS,              // Max consecutive streak = 15 (FAIL)
  PLID_PAT_SMALL_STREAK,         // Small consecutive streak = 8 (FAIL)
  PLID_PAT_ALL_WRONG,            // All 128 iterations corrupted (FAIL)
  PLID_PAT_MORE_THAN_16,         // 32 consecutive clean iters then corrupted (sticky PASS)
  PLID_PAT_15_PLUS_LAST_BIT_ERR, // 15 clean + bit 15 error on 16th iter (FAIL)
  PLID_PAT_LATE_LAST_BIT_ERR,    // Late streak [112..127] with error on exact last UI 2047 (FAIL)
  PLID_PAT_SHIFTED               // 16-bit lane ID rotated/shifted off 16-UI boundary (FAIL)
} plid_lane_mode_e;

// =============================================================================
// Configurable Virtual Sequence Control Panel for MB_RX Top-Level Tests
//   - Published by mbrx_top_base_test::build_phase() via uvm_config_db ("env*", "vseq_cfg")
//   - Child tests override configure_vseq(cfg) to turn knobs with zero new sequences
// =============================================================================
class mbrx_top_vseq_cfg extends uvm_object;
  `uvm_object_utils(mbrx_top_vseq_cfg)

  // ---------------------------------------------------------------------------
  // 1. Hardware Reset & _RESET Bring-Up (runs at start of every test by default)
  // ---------------------------------------------------------------------------
  bit          do_initial_reset            = 1'b1;
  int unsigned reset_mbclk_cycles          = 6;  // RST_n = 0 in _RESET (>= 3 LCLK cycles)
  int unsigned post_reset_mbclk_cycles     = 4;  // RST_n = 1 in _RESET (latches All_Lanes)

  // ---------------------------------------------------------------------------
  // 2. Section 4.1: Per-Lane ID Test Knobs (_MBINIT_REVERSALMB / _MBINIT_REPAIRMB)
  // ---------------------------------------------------------------------------
  bit                                plid_enable             = 1'b0;
  LTSM_states                        plid_states [$];
  logic [WIDTH_DEGRADE_LENGTH-1:0]   plid_width_list [$];
  plid_lane_mode_e                   plid_lane_mode [NUM_LANES];
  int unsigned                       plid_lane_shift [NUM_LANES];

  // Width degrade update & lockout test knobs
  bit                                plid_apply_width_upd    = 1'b0;
  int unsigned                       width_upd_cycles        = 1;
  bit                                plid_inject_mid_width_upd = 1'b0;
  logic [WIDTH_DEGRADE_LENGTH-1:0]   plid_mid_width_val      = Least_Sig_Lanes;
  int unsigned                       plid_mid_width_cycle    = 512;
  bit                                plid_toggle_width_no_upd = 1'b0;
  logic [WIDTH_DEGRADE_LENGTH-1:0]   plid_no_upd_width_val   = Least_Sig_Lanes;

  // ---------------------------------------------------------------------------
  // 3. Handshake Timing, Spacing & Reactive Watchdog Knobs
  // ---------------------------------------------------------------------------
  int unsigned test_resp_cycles            = 1;
  int unsigned pre_valid_idle_cycles       = 2;   // Global Rule #2: >= 1 cycle after Test_Resp
  int unsigned comp_done_timeout_lclk      = 200; // Watchdog waiting for Comparison_Done (LCLK)
  int unsigned post_comp_done_mbclk_cycles = 8;   // Global Rule #3: >= 5 MBCLK return-ack spacing
  time         drain_timeout               = 10us;

  function new(string name = "mbrx_top_vseq_cfg");
    super.new(name);
    plid_states     = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    plid_width_list = '{All_Lanes};
    for (int s = 0; s < NUM_LANES; s++) begin
      plid_lane_mode[s]  = PLID_PAT_ALL_PASS;
      plid_lane_shift[s] = 0;
    end
  endfunction
endclass

`endif // MBRX_TOP_VSEQ_CFG_SVH
