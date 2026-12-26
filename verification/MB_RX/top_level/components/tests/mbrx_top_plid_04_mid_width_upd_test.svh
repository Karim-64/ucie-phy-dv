`ifndef MBRX_TOP_PLID_04_MID_WIDTH_UPD_TEST_SVH
`define MBRX_TOP_PLID_04_MID_WIDTH_UPD_TEST_SVH

// VPlan Section 4.1 - TC_PLID_04: Mid-Test Width_Degrade_Update_Sync (Ignored)
//   Pulses Width_Degrade_Update_Sync = 1 with a new width mid-window (cycle 512)
//   and verifies the active Per-Lane ID test ignores it and completes with pre-test width.
class mbrx_top_plid_04_mid_width_upd_test extends mbrx_top_base_test;
  `uvm_component_utils(mbrx_top_plid_04_mid_width_upd_test)

  function new(string name = "mbrx_top_plid_04_mid_width_upd_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
    cfg.do_initial_reset          = 1'b1;
    cfg.plid_enable               = 1'b1;
    cfg.plid_apply_width_upd      = 1'b1;
    cfg.plid_states               = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    cfg.plid_width_list           = '{All_Lanes, Most_Sig_Lanes};
    cfg.plid_inject_mid_width_upd = 1'b1;
    cfg.plid_mid_width_val        = Least_Sig_Lanes;
    cfg.plid_mid_width_cycle      = 512;
  endfunction
endclass

`endif // MBRX_TOP_PLID_04_MID_WIDTH_UPD_TEST_SVH
