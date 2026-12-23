`ifndef SBTX_TOP_COVERAGE_SVH
`define SBTX_TOP_COVERAGE_SVH

// 1. Declare unique suffixes for each analysis imp port OUTSIDE the class
`uvm_analysis_imp_decl(_ctrl_mod)
`uvm_analysis_imp_decl(_sbrx_sbinit)

class sbtx_top_coverage extends uvm_component;
  `uvm_component_utils(sbtx_top_coverage)

  // 2. Instantiate one analysis implementation port per connected agent
  uvm_analysis_imp_ctrl_mod#(sbtx_top_ctrl_mod_sequence_item, sbtx_top_coverage) ctrl_mod_imp;
  uvm_analysis_imp_sbrx_sbinit#(sbtx_top_sbrx_sbinit_sequence_item, sbtx_top_coverage) sbrx_sbinit_imp;

  // Local handles to hold the latest transactions for sampling
  sbtx_top_ctrl_mod_sequence_item ctrl_mod_item;
  sbtx_top_sbrx_sbinit_sequence_item sbrx_sbinit_item;

  // Synchronization flags so sampling occurs once per clock cycle after all monitors write
  bit ctrl_mod_valid;
  bit sbrx_sbinit_valid;

  // TODO: Shadow state / helper variables for temporal scenarios

  // ===========================================================================
  // ctrl_mod interface coverage (generic, one coverpoint per signal)
  // TODO: replace / extend with scenario covergroups (iff gates, crosses, transitions)
  // ===========================================================================
  covergroup cg_ctrl_mod;
    option.per_instance = 1;

    cp_RST_n: coverpoint ctrl_mod_item.RST_n;
    cp_State: coverpoint ctrl_mod_item.State {
      option.auto_bin_max = 16;
    }
    cp_Send_Pattern: coverpoint ctrl_mod_item.Send_Pattern;
    cp_Progress_Stop: coverpoint ctrl_mod_item.Progress_Stop;
    cp_pl_cfg_crd: coverpoint ctrl_mod_item.pl_cfg_crd;
    cp_UIE: coverpoint ctrl_mod_item.UIE;
    cp_PHY_Resend_Req: coverpoint ctrl_mod_item.PHY_Resend_Req;
    cp_Pattern_Done_Synch: coverpoint ctrl_mod_item.Pattern_Done_Synch;
    cp_Ser_Done: coverpoint ctrl_mod_item.Ser_Done;
    cp_Comp_Vld: coverpoint ctrl_mod_item.Comp_Vld;
    cp_Completion_Message: coverpoint ctrl_mod_item.Completion_Message {
      option.auto_bin_max = 16;
    }
  endgroup

  // ===========================================================================
  // sbrx_sbinit interface coverage (generic, one coverpoint per signal)
  // TODO: replace / extend with scenario covergroups (iff gates, crosses, transitions)
  // ===========================================================================
  covergroup cg_sbrx_sbinit;
    option.per_instance = 1;

    cp_SB_RST_n: coverpoint sbrx_sbinit_item.SB_RST_n;
    cp_Pattern_Detected: coverpoint sbrx_sbinit_item.Pattern_Detected;
    cp_Pattern_Done: coverpoint sbrx_sbinit_item.Pattern_Done;
  endgroup

  // ===========================================================================
  // Constructor & Build Phase
  // ===========================================================================
  function new(string name = "sbtx_top_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_ctrl_mod = new();
    cg_sbrx_sbinit = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ctrl_mod_imp = new("ctrl_mod_imp", this);
    sbrx_sbinit_imp = new("sbrx_sbinit_imp", this);
    ctrl_mod_item = sbtx_top_ctrl_mod_sequence_item::type_id::create("ctrl_mod_item");
    sbrx_sbinit_item = sbtx_top_sbrx_sbinit_sequence_item::type_id::create("sbrx_sbinit_item");
  endfunction

  // ===========================================================================
  // Monitor Write Callbacks & Cycle-Aligned Sampling
  // ===========================================================================
  virtual function void write_ctrl_mod(sbtx_top_ctrl_mod_sequence_item t);
    ctrl_mod_item = t;
    ctrl_mod_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_sbrx_sbinit(sbtx_top_sbrx_sbinit_sequence_item t);
    sbrx_sbinit_item = t;
    sbrx_sbinit_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  // True once every connected monitor has written its item for the current cycle
  virtual function bit all_valid();
    return ctrl_mod_valid && sbrx_sbinit_valid;
  endfunction

  // Samples all covergroups for the current clock edge, then advances the shadow state
  virtual function void sample_and_advance();
    ctrl_mod_valid = 1'b0;
    sbrx_sbinit_valid = 1'b0;

    // 1. Sample all covergroups using the current cycle items
    cg_ctrl_mod.sample();
    cg_sbrx_sbinit.sample();

    // 2. Advance shadow state for the next cycle
    update_state();
  endfunction

  virtual function void update_state();
    // TODO: Update shadow state variables used by temporal coverage
  endfunction
endclass

`endif // SBTX_TOP_COVERAGE_SVH
