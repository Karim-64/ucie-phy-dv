`ifndef SBTX_TOP_VSEQ_CFG_SVH
`define SBTX_TOP_VSEQ_CFG_SVH

// =============================================================================
// sbtx_top_vseq_cfg — Central Scenario Configuration Object
// =============================================================================
// Passed from any test to sbtx_top_vseq via uvm_config_db:
//   uvm_config_db#(sbtx_top_vseq_cfg)::set(this, "env.vseqr", "vseq_cfg", vseq_cfg);
//
// Tests only override the knobs they care about; all other knobs keep safe
// defaults so you never need to write a new sequence class per test.
// =============================================================================
class sbtx_top_vseq_cfg extends uvm_object;
  `uvm_object_utils(sbtx_top_vseq_cfg)

  // ---------------------------------------------------------------------------
  // 1. Reset & SBINIT Bring-Up Knobs (ctrl + sbrx_sbinit)
  // ---------------------------------------------------------------------------
  int unsigned reset_lclk_cycles         = 5;
  int unsigned post_reset_lclk_cycles    = 4;
  int unsigned reset_sbclk_cycles        = 3;
  int unsigned post_reset_sbclk_cycles   = 2;

  bit          do_sbinit                 = 1'b1;
  int unsigned sbinit_enter_lclk_cycles  = 6;
  int unsigned pre_detect_sbclk_cycles   = 3;
  int unsigned detect_pulse_sbclk_cycles = 3;
  int unsigned post_sbinit_hold_cycles   = 10;
  int unsigned ctrl_pat_done_timeout_lclk= 5000;  // fast bring-up default
  int unsigned sbrx_pat_done_timeout_sclk= 2000;  // 5000\2.5  
  LTSM_state_e post_sbinit_state         = ACTIVE;

  // ---------------------------------------------------------------------------
  // 2. D2D / RDI Traffic Knobs (wr_control_seqr)
  // ---------------------------------------------------------------------------
  bit          d2d_enable                = 1'b0;
  int unsigned d2d_num_pkts              = 10;
  bit          d2d_allow_local_rar       = 1'b1; // RAR with dstid[2] == 0 -> UIRB
  bit          d2d_allow_remote_rar      = 1'b1; // RAR with dstid[2] == 1 -> SBTX_DATA
  bit          d2d_allow_msg             = 1'b1; // SB_MSG_NO_DATA, SB_MSG_WITH_64B_DATA
  bit          d2d_allow_comp            = 1'b1; // SB_CMPL_*
  bit          d2d_allow_illegal_op      = 1'b0; // Reserved/illegal 5-bit opcodes
  int unsigned d2d_min_idle_cycles       = 0;    // 0 -> back-to-back
  int unsigned d2d_max_idle_cycles       = 4;
  int unsigned d2d_cp_err_pct            = 0;    // 0..100 (%)
  int unsigned d2d_dp_err_pct            = 0;    // 0..100 (%)
  int unsigned d2d_drain_lclk_cycles     = 5;

  // ---------------------------------------------------------------------------
  // 3. Controller / PHY Traffic Knobs (pe_phy_seqr)
  // ---------------------------------------------------------------------------
  bit          phy_enable                = 1'b0;
  int unsigned phy_num_msgs              = 0;
  int unsigned phy_two_phase_pct         = 50;   // 0..100 (%) chance of 2-phase msg
  int unsigned phy_min_gap_cycles        = 2;
  int unsigned phy_max_gap_cycles        = 6;

  // ---------------------------------------------------------------------------
  // 4. Reactive UIRB Responder Knobs (decoder_uirb_seqr)
  // ---------------------------------------------------------------------------
  bit          uirb_enable               = 1'b1; // Background reactive slave
  int unsigned uirb_min_delay            = 1;    // Min LCLK cycles to assert uirb_done
  int unsigned uirb_max_delay            = 5;    // Max LCLK cycles (thesis default <= 5)

  // ---------------------------------------------------------------------------
  // 5. End-of-Test Drain Timeout
  // ---------------------------------------------------------------------------
  time         drain_timeout             = 200us;

  function new(string name = "sbtx_top_vseq_cfg");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf(
      "sbtx_top_vseq_cfg: do_sbinit=%0b post_state=%s | d2d(en=%0b n=%0d loc_rar=%0b rem_rar=%0b msg=%0b comp=%0b idle=[%0d:%0d] cp_err=%0d%% dp_err=%0d%%) | phy(en=%0b n=%0d 2p=%0d%%) | uirb(en=%0b dly=[%0d:%0d])",
      do_sbinit, post_sbinit_state.name(),
      d2d_enable, d2d_num_pkts, d2d_allow_local_rar, d2d_allow_remote_rar,
      d2d_allow_msg, d2d_allow_comp, d2d_min_idle_cycles, d2d_max_idle_cycles,
      d2d_cp_err_pct, d2d_dp_err_pct,
      phy_enable, phy_num_msgs, phy_two_phase_pct,
      uirb_enable, uirb_min_delay, uirb_max_delay
    );
  endfunction
endclass

`endif // SBTX_TOP_VSEQ_CFG_SVH
