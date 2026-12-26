`ifndef SBTX_TOP_RDI_ALL_OPCODES_CR_TEST_SVH
`define SBTX_TOP_RDI_ALL_OPCODES_CR_TEST_SVH

// =============================================================================
// VPlan F10: sbtx_top_rdi_all_opcodes_cr_test
// =============================================================================
// Verifies all 13 valid RDI D2D opcodes (2-phase & 4-phase framing, Local RARs
// via reactive UIRB, Remote RARs, Completions, and Messages) with randomized
// inter-packet idle gaps in ACTIVE state.
//
// Notice: ZERO new sequence classes! This test only overrides configure_vseq()
// and lets sbtx_top_base_test publish the config via uvm_config_db.
// =============================================================================
class sbtx_top_rdi_all_opcodes_cr_test extends sbtx_top_base_test;
  `uvm_component_utils(sbtx_top_rdi_all_opcodes_cr_test)

  function new(string name = "sbtx_top_rdi_all_opcodes_cr_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(sbtx_top_vseq_cfg cfg);
    cfg.do_sbinit            = 1'b1;
    cfg.post_sbinit_state    = ACTIVE;

    // Enable constrained-random D2D traffic across all 13 valid opcodes
    cfg.d2d_enable           = 1'b1;
    cfg.d2d_num_pkts         = 30;
    cfg.d2d_allow_local_rar  = 1'b1;
    cfg.d2d_allow_remote_rar = 1'b1;
    cfg.d2d_allow_msg        = 1'b1;
    cfg.d2d_allow_comp       = 1'b1;
    cfg.d2d_allow_illegal_op = 1'b0;
    cfg.d2d_min_idle_cycles  = 0;
    cfg.d2d_max_idle_cycles  = 8;
    cfg.d2d_cp_err_pct       = 0;
    cfg.d2d_dp_err_pct       = 0;

    // Keep reactive UIRB responder active for Local RARs (1..5 LCLK latency)
    cfg.uirb_enable          = 1'b1;
    cfg.uirb_min_delay       = 1;
    cfg.uirb_max_delay       = 5;

    // Allow sufficient SBCLK serialization drain time for ~30 mixed packets
    cfg.drain_timeout        = 200us;
  endfunction
endclass

`endif // SBTX_TOP_RDI_ALL_OPCODES_CR_TEST_SVH
