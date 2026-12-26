`ifndef MBRX_TOP_PLID_02_SHIFTED_TEST_SVH
`define MBRX_TOP_PLID_02_SHIFTED_TEST_SVH

// VPlan Section 4.1 - TC_PLID_02: Bit-Shifted Per-Lane ID Patterns
//   Shifts the 16-bit lane ID pattern off 16-UI boundaries on odd lanes (+1..+15 UIs)
//   while keeping even lanes aligned; starts with a full hardware reset.
class mbrx_top_plid_02_shifted_test extends mbrx_top_base_test;
  `uvm_component_utils(mbrx_top_plid_02_shifted_test)

  function new(string name = "mbrx_top_plid_02_shifted_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
    int unsigned shifts [8] = '{1, 2, 4, 7, 8, 11, 13, 15};

    cfg.do_initial_reset = 1'b1;
    cfg.plid_enable      = 1'b1;
    cfg.plid_states      = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    cfg.plid_width_list  = '{All_Lanes};

    for (int s = 0; s < NUM_LANES; s++) begin
      if (s % 2 == 0) begin
        cfg.plid_lane_mode[s]  = PLID_PAT_ALL_PASS; // aligned -> PASS (1)
        cfg.plid_lane_shift[s] = 0;
      end else begin
        cfg.plid_lane_mode[s]  = PLID_PAT_SHIFTED;  // shifted -> FAIL (0)
        cfg.plid_lane_shift[s] = shifts[s / 2];
      end
    end
  endfunction
endclass

`endif // MBRX_TOP_PLID_02_SHIFTED_TEST_SVH
