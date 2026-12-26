`ifndef MBRX_TOP_PLID_01_DIVERSE_TEST_SVH
`define MBRX_TOP_PLID_01_DIVERSE_TEST_SVH

// VPlan Section 4.1 - TC_PLID_01: Per-Lane Diverse Pass/Fail Patterns
//   Applies all TC_RVAL_01..TC_RVAL_07 streak cases simultaneously across the 16 lanes
//   in both _MBINIT_REVERSALMB and _MBINIT_REPAIRMB, starting with a full hardware reset.
class mbrx_top_plid_01_diverse_test extends mbrx_top_base_test;
  `uvm_component_utils(mbrx_top_plid_01_diverse_test)

  function new(string name = "mbrx_top_plid_01_diverse_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
    cfg.do_initial_reset = 1'b1;
    cfg.plid_enable      = 1'b1;
    cfg.plid_states      = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    cfg.plid_width_list  = '{All_Lanes};

    // Diverse pass/fail streak cases in parallel across all 16 lanes (expected faulty_lanes = 16'h590F)
    cfg.plid_lane_mode[0]  = PLID_PAT_ALL_PASS;             // PASS (1)
    cfg.plid_lane_mode[1]  = PLID_PAT_EXACT_16_EARLY;       // PASS (1)
    cfg.plid_lane_mode[2]  = PLID_PAT_EXACT_16_MID;         // PASS (1)
    cfg.plid_lane_mode[3]  = PLID_PAT_EXACT_16_LATE;        // PASS (1) - exact UI 2047 boundary
    cfg.plid_lane_mode[4]  = PLID_PAT_NON_CONS_16;          // FAIL (0)
    cfg.plid_lane_mode[5]  = PLID_PAT_15_CONS;              // FAIL (0)
    cfg.plid_lane_mode[6]  = PLID_PAT_SMALL_STREAK;         // FAIL (0)
    cfg.plid_lane_mode[7]  = PLID_PAT_ALL_WRONG;            // FAIL (0)
    cfg.plid_lane_mode[8]  = PLID_PAT_MORE_THAN_16;         // PASS (1) - sticky pass
    cfg.plid_lane_mode[9]  = PLID_PAT_15_PLUS_LAST_BIT_ERR; // FAIL (0)
    cfg.plid_lane_mode[10] = PLID_PAT_LATE_LAST_BIT_ERR;    // FAIL (0) - exact UI 2047 error
    cfg.plid_lane_mode[11] = PLID_PAT_ALL_PASS;             // PASS (1)
    cfg.plid_lane_mode[12] = PLID_PAT_EXACT_16_EARLY;       // PASS (1)
    cfg.plid_lane_mode[13] = PLID_PAT_15_CONS;              // FAIL (0)
    cfg.plid_lane_mode[14] = PLID_PAT_EXACT_16_LATE;        // PASS (1)
    cfg.plid_lane_mode[15] = PLID_PAT_ALL_WRONG;            // FAIL (0)
  endfunction
endclass

`endif // MBRX_TOP_PLID_01_DIVERSE_TEST_SVH
