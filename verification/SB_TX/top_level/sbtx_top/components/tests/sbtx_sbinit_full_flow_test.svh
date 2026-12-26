`ifndef SBTX_SBINIT_FULL_FLOW_TEST_SVH
`define SBTX_SBINIT_FULL_FLOW_TEST_SVH

// =============================================================================
// FLOW-01 Combined Sanity Test: sbtx_sbinit_full_flow_test
// =============================================================================
// Covers VPlan items together in one end-to-end flow:
//   - 1.1: RESET silence (Send_Pattern=1 while State==RESET) -> SBINIT start
//   - 1.2: Randomized pre-detection bursts [1:6] -> 4x 96-UI tail + done pulses
//   - 1.3: SBINIT_out_of_Reset repeat loop [2:6] frames (Ser_Done stays 0)
//   - 1.4: Send_Pattern drop (stay in SBINIT) -> SBINIT_done -> Ser_Done=1
//   - 1.9: Exit SBINIT (>=3 SBCLK) -> re-enter SBINIT -> full bring-up repeats
// =============================================================================
class sbtx_sbinit_full_flow_test extends sbtx_top_base_test;
  `uvm_component_utils(sbtx_sbinit_full_flow_test)

  function new(string name = "sbtx_sbinit_full_flow_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(sbtx_top_vseq_cfg cfg);
    // Step 1 [1.1 — RESET silence & SBINIT start]:
    //   TODO: Enable cfg.reset_assert_send_pattern = 1'b1;
    //   TODO: Randomize cfg.pre_sbinit_idle_lclk (e.g., [0:10]);
    //   TODO: Keep cfg.do_sbinit = 1'b1;

    // Step 2 [1.2 — Pre-detection bursts & 4x tail]:
    //   TODO: Randomize cfg.pre_detect_bursts inside {[1:6]};
    //   TODO: Compute timeouts from T_sbclk/T_lclk (2.5) + CDC margin!
    //         cfg.sbrx_pat_done_timeout_sbclk = ...;
    //         cfg.ctrl_pat_done_timeout_lclk  = ...;

    // Step 3 [1.3 — SBINIT_out_of_Reset loop]:
    //   TODO: Randomize cfg.oor_repeat_frames inside {[2:6]};

    // Step 4 [1.4 — Send_Pattern drop & SBINIT_done]:
    //   TODO: Set cfg.send_sbinit_done_in_sbinit = 1'b1;
    //   TODO: Enable cfg.phy_enable = 1'b1; cfg.phy_num_msgs = 1; (SBINIT_done)

    // Step 5 [1.9 — SBINIT Exit & Re-Entry]:
    //   TODO: Set cfg.do_sbinit_reentry = 1'b1;
    //   TODO: Randomize cfg.reentry_exit_state (MBINIT, ACTIVE, or RESET);
    //   TODO: Randomize cfg.reentry_hold_lclk (>= 3 SBCLK = >= 8 LCLK);

    // Step 6 [Drain]:
    //   TODO: Set cfg.drain_timeout high enough for BOTH bring-ups + OOR loop
    //         (e.g., 500us).
  endfunction
endclass

`endif // SBTX_SBINIT_FULL_FLOW_TEST_SVH
