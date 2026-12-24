`ifndef DEMAPPER_MBRX_COVERAGE_SVH
`define DEMAPPER_MBRX_COVERAGE_SVH

// 1. Declare unique suffixes for each analysis imp port OUTSIDE the class
`uvm_analysis_imp_decl(_mb)
`uvm_analysis_imp_decl(_lclk)

class Demapper_MBRX_coverage extends uvm_component;
  `uvm_component_utils(Demapper_MBRX_coverage)

  // 2. Instantiate one analysis implementation port per connected agent
  uvm_analysis_imp_mb#(Demapper_MBRX_MB_sequence_item, Demapper_MBRX_coverage) mb_imp;
  uvm_analysis_imp_lclk#(Demapper_MBRX_LCLK_sequence_item, Demapper_MBRX_coverage) lclk_imp;

  // Local handles to hold the latest transactions for sampling
  Demapper_MBRX_MB_sequence_item mb_item;
  Demapper_MBRX_LCLK_sequence_item lclk_item;

  // Synchronization flags so sampling occurs once per clock cycle after all monitors write
  bit mb_valid;
  bit lclk_valid;

  covergroup cg_mb;
    option.per_instance = 1;

    cp_r_rst_n: coverpoint mb_item.r_rst_n;

    cp_ip_bytes: coverpoint mb_item.ip_bytes {
      option.auto_bin_max = 16;
    }

    cp_valid_detected: coverpoint mb_item.valid_detected;
    cp_width_degrade_update: coverpoint mb_item.width_degrade_update;

    cp_width_mode: coverpoint mb_item.width_degrade {
      bins normal       = {3'b011};
      bins degraded_001 = {3'b001};
      bins degraded_010 = {3'b010};
      ignore_bins invalid_width = {
        3'b000, 3'b100, 3'b101, 3'b110, 3'b111
      };
    }

    cp_valid_frame_err: coverpoint mb_item.valid_frame_err;
    cp_dete_succ: coverpoint mb_item.dete_succ;
    cp_deser_done: coverpoint mb_item.deser_done;

    cp_ltsm_state: coverpoint mb_item.ltsm_state {
      bins reset = {_RESET};
      bins active = {_ACTIVE};
      bins other_states = {
        _SBINIT,
        _MBINIT_PARAM,
        _MBINIT_CAL,
        _MBINIT_REPAIRCLK,
        _MBINIT_REPAIRVAL,
        _MBINIT_REVERSALMB,
        _MBINIT_REPAIRMB,
        _MBTRAIN_VALVREF,
        _MBTRAIN_DATAVREF,
        _MBTRAIN_SPEEDIDLE,
        _MBTRAIN_TXSELFCAL,
        _MBTRAIN_RXCLKCAL,
        _MBTRAIN_VALTRAINCENTER,
        _MBTRAIN_VALTRAINVREF,
        _MBTRAIN_DATATRAINCENTER1,
        _MBTRAIN_DATATRAINVREF,
        _MBTRAIN_RXDESKEW,
        _MBTRAIN_DATATRAINCENTER2,
        _MBTRAIN_LINKSPEED,
        _MBTRAIN_REPAIR,
        _LINKINIT,
        _PHYRETRAIN,
        _TRAINERROR
      };
    }
    cp_o_full: coverpoint mb_item.o_full;

    width_update_cross: cross cp_width_degrade_update, cp_width_mode;

    state_width_cross: cross cp_ltsm_state, width_update_cross{
      bins active_W_width = binsof(cp_ltsm_state.active);
      ignore_bins non_active = !binsof(cp_ltsm_state.active);
    }

    frame_result_cross: cross cp_valid_frame_err, cp_dete_succ{
      illegal_bins illegal = binsof(cp_valid_frame_err) intersect {1} && binsof(cp_dete_succ) intersect {1};
    }

  endgroup

  covergroup cg_lclk;
    option.per_instance = 1;
    
    cp_l_rst_n: coverpoint lclk_item.l_rst_n;
    cp_mb_rx_done: coverpoint lclk_item.mb_rx_done;
    cp_pl_data: coverpoint lclk_item.pl_data {
      option.auto_bin_max = 16;
    }
    cp_pl_valid: coverpoint lclk_item.pl_valid;
    cp_pl_error: coverpoint lclk_item.pl_error;
    cp_o_empty: coverpoint lclk_item.o_empty;

    // Cross coverage
    valid_error_cross: cross cp_pl_valid, cp_pl_error{
      illegal_bins illegal = binsof(cp_pl_valid) intersect {0} && binsof(cp_pl_error) intersect {1};
    }

    valid_empty_cross: cross cp_pl_valid, cp_o_empty;

    error_empty_cross: cross cp_pl_error, cp_o_empty;

    reset_empty_cross: cross cp_l_rst_n, cp_o_empty{
      illegal_bins illegal = binsof(cp_l_rst_n) intersect {0} && binsof(cp_o_empty) intersect {0};
    }
  endgroup

  function new(string name = "Demapper_MBRX_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_mb = new();
    cg_lclk = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mb_imp = new("mb_imp", this);
    lclk_imp = new("lclk_imp", this);
    mb_item = Demapper_MBRX_MB_sequence_item::type_id::create("mb_item");
    lclk_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("lclk_item");
  endfunction

  // ===========================================================================
  // Monitor Write Callbacks & Cycle-Aligned Sampling
  // ===========================================================================
  virtual function void write_mb(Demapper_MBRX_MB_sequence_item t);
    mb_item = t;
    mb_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  virtual function void write_lclk(Demapper_MBRX_LCLK_sequence_item t);
    lclk_item = t;
    lclk_valid = 1'b1;
    if (all_valid()) sample_and_advance();
  endfunction

  // True once every connected monitor has written its item for the current cycle
  virtual function bit all_valid();
    return mb_valid && lclk_valid;
  endfunction

  // Samples all covergroups for the current clock edge, then advances the shadow state
  virtual function void sample_and_advance();
    mb_valid = 1'b0;
    lclk_valid = 1'b0;

    // 1. Sample all covergroups using the current cycle items
    cg_mb.sample();
    cg_lclk.sample();

    // 2. Advance shadow state for the next cycle
    update_state();
  endfunction

  virtual function void update_state();
  endfunction
endclass

`endif // DEMAPPER_MBRX_COVERAGE_SVH
