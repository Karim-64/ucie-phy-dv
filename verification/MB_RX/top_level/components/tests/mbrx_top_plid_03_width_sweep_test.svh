`ifndef MBRX_TOP_PLID_03_WIDTH_SWEEP_TEST_SVH
`define MBRX_TOP_PLID_03_WIDTH_SWEEP_TEST_SVH

// VPlan Section 4.1 - TC_PLID_03: Width Degrade Sweep & Invalid Width Encodings
//   Sweeps width_degrade2 across x16 (3'b011), lower x8 (3'b001), upper x8 (3'b010),
//   and all invalid encodings (3'b000, 3'b100..3'b111); starts with a full hardware reset.
class mbrx_top_plid_03_width_sweep_test extends mbrx_top_base_test;
  `uvm_component_utils(mbrx_top_plid_03_width_sweep_test)

  function new(string name = "mbrx_top_plid_03_width_sweep_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
    cfg.do_initial_reset     = 1'b1;
    cfg.plid_enable          = 1'b1;
    cfg.plid_apply_width_upd = 1'b1;
    cfg.plid_states          = '{_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
    cfg.plid_width_list      = '{
      All_Lanes,       // 3'b011 -> 16'hFFFF
      Least_Sig_Lanes, // 3'b001 -> 16'h00FF
      Most_Sig_Lanes,  // 3'b010 -> 16'hFF00
      3'b000,          // invalid -> 16'h0000
      3'b100,          // invalid -> 16'h0000
      3'b101,          // invalid -> 16'h0000
      3'b110,          // invalid -> 16'h0000
      3'b111           // invalid -> 16'h0000
    };
  endfunction
endclass

`endif // MBRX_TOP_PLID_03_WIDTH_SWEEP_TEST_SVH
