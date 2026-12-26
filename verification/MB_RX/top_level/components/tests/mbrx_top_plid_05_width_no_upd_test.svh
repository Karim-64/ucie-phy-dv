`ifndef MBRX_TOP_PLID_05_WIDTH_NO_UPD_TEST_SVH
`define MBRX_TOP_PLID_05_WIDTH_NO_UPD_TEST_SVH

// VPlan Section 4.1 - TC_PLID_05: Change width_degrade2 Without Width_Degrade_Update_Sync
//   Toggles width_degrade2 to Least_Sig_Lanes while keeping Width_Degrade_Update_Sync = 0
//   and verifies DUT retains the previous latched All_Lanes width.
class mbrx_top_plid_05_width_no_upd_test extends mbrx_top_base_test;
  `uvm_component_utils(mbrx_top_plid_05_width_no_upd_test)

  function new(string name = "mbrx_top_plid_05_width_no_upd_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
    cfg.do_initial_reset         = 1'b1;
    cfg.plid_enable              = 1'b1;
    cfg.plid_apply_width_upd     = 1'b0; // keep post-reset All_Lanes
    cfg.plid_states              = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    cfg.plid_width_list          = '{All_Lanes};
    cfg.plid_toggle_width_no_upd = 1'b1;
    cfg.plid_no_upd_width_val    = Least_Sig_Lanes;
  endfunction
endclass

`endif // MBRX_TOP_PLID_05_WIDTH_NO_UPD_TEST_SVH
