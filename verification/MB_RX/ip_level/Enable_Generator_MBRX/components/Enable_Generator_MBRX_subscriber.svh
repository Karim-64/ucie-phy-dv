`ifndef ENABLE_GENERATOR_MBRX_SUBSCRIBER_SVH
`define ENABLE_GENERATOR_MBRX_SUBSCRIBER_SVH

class Enable_Generator_MBRX_subscriber extends uvm_subscriber #(Enable_Generator_MBRX_sequence_item);
  `uvm_component_utils(Enable_Generator_MBRX_subscriber)

  Enable_Generator_MBRX_sequence_item cov_tr;

  // Black-box tracked context for protocol-aware & transition coverage
  bit         prev_valid;
  bit         prev_chunk;
  bit         prev_armed;
  bit         prev_term;
  bit         prev_was_bringup;
  logic [4:0] prev_state  = _RESET;
  logic [2:0] width_reg   = 3'b011;

  // Per-sample derived helper fields
  bit         is_valid_train;
  bit         is_per_lane_id;
  bit         is_data_lfsr;
  bit         is_bringup;
  bit         test_end;
  bit         rel_term;
  bit         width_valid;
  bit         eff_chunk;
  bit         eff_armed;
  logic [1:0] valid_edge;
  logic [2:0] term_vec;
  logic [1:0] mode_vec;
  logic [4:0] en_vec;
  logic [3:0] active_out_vec;
  logic [1:0] rst_ctx;        // 0:idle, 1:bringup_active, 2:active_chunk, 3:armed_idle
  logic [1:0] upd_ctx;        // 0:idle, 1:mid_window, 2:term_cycle, 3:reset_hw_or_sw

  // ===========================================================================
  // Protocol-Aware Functional Coverage Group (VPlan Section 6)
  // ===========================================================================
  covergroup Enable_Generator_MBRX_cg;
    option.per_instance = 1;

    // -------------------------------------------------------------------------
    // 1. Base Coverpoints (zero double-counting; cross-helpers use weight = 0)
    // -------------------------------------------------------------------------
    cp_rst_n: coverpoint cov_tr.RST_n {
      bins reset_low  = {1'b0};
      bins reset_high = {1'b1};
    }

    cp_ltsm_all_states: coverpoint cov_tr.LTSM_State iff (cov_tr.RST_n) {
      bins st_reset                    = {_RESET};
      bins st_sbinit                   = {_SBINIT};
      bins st_mbinit_param             = {_MBINIT_PARAM};
      bins st_mbinit_cal               = {_MBINIT_CAL};
      bins st_mbinit_repairclk         = {_MBINIT_REPAIRCLK};
      bins st_mbinit_repairval         = {_MBINIT_REPAIRVAL};
      bins st_mbinit_reversalmb        = {_MBINIT_REVERSALMB};
      bins st_mbinit_repairmb          = {_MBINIT_REPAIRMB};
      bins st_mbtrain_valvref          = {_MBTRAIN_VALVREF};
      bins st_mbtrain_datavref         = {_MBTRAIN_DATAVREF};
      bins st_mbtrain_speedidle        = {_MBTRAIN_SPEEDIDLE};
      bins st_mbtrain_txselfcal        = {_MBTRAIN_TXSELFCAL};
      bins st_mbtrain_rxclkcal         = {_MBTRAIN_RXCLKCAL};
      bins st_mbtrain_valtraincenter   = {_MBTRAIN_VALTRAINCENTER};
      bins st_mbtrain_valtrainvref     = {_MBTRAIN_VALTRAINVREF};
      bins st_mbtrain_datatraincenter1 = {_MBTRAIN_DATATRAINCENTER1};
      bins st_mbtrain_datatrainvref    = {_MBTRAIN_DATATRAINVREF};
      bins st_mbtrain_rxdeskew         = {_MBTRAIN_RXDESKEW};
      bins st_mbtrain_datatraincenter2 = {_MBTRAIN_DATATRAINCENTER2};
      bins st_mbtrain_linkspeed        = {_MBTRAIN_LINKSPEED};
      bins st_mbtrain_repair           = {_MBTRAIN_REPAIR};
      bins st_linkinit                 = {_LINKINIT};
      bins st_active                   = {_ACTIVE};
      bins st_phyretrain               = {_PHYRETRAIN};
      bins st_trainerror               = {_TRAINERROR};
      bins st_reserved                 = {[5'b11001:5'b11111]};
    }

    // Grouping coverpoint strictly for crosses (weight = 0 avoids double-counting)
    cp_ltsm_category: coverpoint cov_tr.LTSM_State {
      option.weight = 0;
      bins RESET       = {_RESET};
      bins VALID_TRAIN = {_MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF};
      bins PER_LANE_ID = {_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
      bins DATA_LFSR   = {_MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
                          _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED};
      bins ACTIVE      = {_ACTIVE};
      bins INACTIVE    = {_SBINIT, _MBINIT_PARAM, _MBINIT_CAL, _MBINIT_REPAIRCLK,
                          _MBTRAIN_SPEEDIDLE, _MBTRAIN_TXSELFCAL, _MBTRAIN_RXCLKCAL,
                          _MBTRAIN_REPAIR, _LINKINIT, _PHYRETRAIN, _TRAINERROR,
                          [5'b11001:5'b11111]};
    }

    cp_width_update_val: coverpoint cov_tr.Width_Degrade iff (cov_tr.RST_n && cov_tr.Width_Degrade_Update) {
      bins x16     = {3'b011};
      bins low_x8  = {3'b001};
      bins high_x8 = {3'b010};
      bins ill_000 = {3'b000};
      bins ill_100 = {3'b100};
      bins ill_101 = {3'b101};
      bins ill_110 = {3'b110};
      bins ill_111 = {3'b111};
    }

    cp_latched_width: coverpoint width_reg iff (cov_tr.RST_n) {
      option.weight = 0;
      bins x16     = {3'b011};
      bins low_x8  = {3'b001};
      bins high_x8 = {3'b010};
      bins illegal = {3'b000, 3'b100, 3'b101, 3'b110, 3'b111};
    }

    cp_term_pulses: coverpoint term_vec iff (cov_tr.RST_n) {
      bins none               = {3'b000};
      bins detec_succ_only    = {3'b100};
      bins valid_err_only     = {3'b010};
      bins comp_done_only     = {3'b001};
      bins multi_simultaneous = {3'b011, 3'b101, 3'b110, 3'b111};
    }

    cp_valid_edge: coverpoint valid_edge iff (cov_tr.RST_n) {
      bins low_idle     = {2'b00};
      bins rising_edge  = {2'b01};
      bins falling_edge = {2'b10};
      bins high_hold    = {2'b11};
    }

    cp_mode_selects: coverpoint mode_vec iff (cov_tr.RST_n) {
      bins         default_00  = {2'b00};
      bins         per_lane_10 = {2'b10};
      bins         data_lfsr_01 = {2'b01};
      illegal_bins both_high   = {2'b11};
    }

    // Cross-helper coverpoints (weight = 0)
    cp_enables: coverpoint en_vec iff (cov_tr.RST_n) {
      option.weight = 0;
      bins         idle_00000 = {5'b00000};
      bins         vchk_only  = {5'b10000};
      bins         cmp_only   = {5'b00100};
      bins         lfsr_cmp   = {5'b01100};
      bins         act_x16    = {5'b11011};
      bins         act_low8   = {5'b11010};
      bins         act_high8  = {5'b11001};
      illegal_bins bad_vec    = default;
    }

    cp_vld_det: coverpoint cov_tr.Valid_Detected iff (cov_tr.RST_n) {
      option.weight = 0;
      bins zero = {1'b0};
      bins one  = {1'b1};
    }

    cp_active_out: coverpoint active_out_vec iff (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE &&
                                                  (cov_tr.Vchk_EN || cov_tr.Valid_Detected)) {
      option.weight = 0;
      bins         off_0000  = {4'b0000};
      bins         x16_1111  = {4'b1111};
      bins         low_1110  = {4'b1110};
      bins         high_1101 = {4'b1101};
      illegal_bins bad_act   = default;
    }

    cp_bringup_cat: coverpoint cov_tr.LTSM_State iff (cov_tr.RST_n && is_bringup) {
      option.weight = 0;
      bins VALID_TRAIN = {_MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF};
      bins PER_LANE_ID = {_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
      bins DATA_LFSR   = {_MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
                          _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED};
    }

    cp_pre_armed: coverpoint eff_armed iff (cov_tr.RST_n && is_bringup) {
      option.weight = 0;
      bins unarmed = {1'b0};
      bins armed   = {1'b1};
    }

    cp_test_resp_bu: coverpoint cov_tr.Test_Resp iff (cov_tr.RST_n && is_bringup) {
      option.weight = 0;
      bins low  = {1'b0};
      bins high = {1'b1};
    }

    cp_rel_term_bu: coverpoint rel_term iff (cov_tr.RST_n && is_bringup) {
      option.weight = 0;
      bins low  = {1'b0};
      bins high = {1'b1};
    }

    cp_upd_ctx: coverpoint upd_ctx iff (cov_tr.Width_Degrade_Update) {
      option.weight = 0;
      bins idle           = {2'd0};
      bins mid_window     = {2'd1};
      bins term_cycle     = {2'd2};
      bins reset_hw_or_sw = {2'd3};
    }

    cp_upd_width_class: coverpoint cov_tr.Width_Degrade iff (cov_tr.Width_Degrade_Update) {
      option.weight = 0;
      bins x16     = {3'b011};
      bins low_x8  = {3'b001};
      bins high_x8 = {3'b010};
      bins illegal = {3'b000, 3'b100, 3'b101, 3'b110, 3'b111};
    }

    // -------------------------------------------------------------------------
    // 2. Hardware Reset Coverage (VPlan Section 6.2 — cx_rst_x_context)
    // -------------------------------------------------------------------------
    cp_rst_cat: coverpoint cov_tr.LTSM_State iff (!cov_tr.RST_n) {
      bins RESET       = {_RESET};
      bins VALID_TRAIN = {_MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF};
      bins PER_LANE_ID = {_MBINIT_REVERSALMB, _MBINIT_REPAIRMB};
      bins DATA_LFSR   = {_MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
                          _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED};
      bins ACTIVE      = {_ACTIVE};
      bins INACTIVE    = {_SBINIT, _MBINIT_PARAM, _MBINIT_CAL, _MBINIT_REPAIRCLK,
                          _MBTRAIN_SPEEDIDLE, _MBTRAIN_TXSELFCAL, _MBTRAIN_RXCLKCAL,
                          _MBTRAIN_REPAIR, _LINKINIT, _PHYRETRAIN, _TRAINERROR,
                          [5'b11001:5'b11111]};
    }

    cp_rst_ctx: coverpoint rst_ctx iff (!cov_tr.RST_n) {
      bins idle           = {2'd0};
      bins bringup_active = {2'd1};
      bins active_chunk   = {2'd2};
      bins armed_idle     = {2'd3};
    }

    cp_rst_outputs_zero: coverpoint ({en_vec, cov_tr.Valid_Detected, mode_vec} == 8'h00) iff (!cov_tr.RST_n) {
      bins         all_zero = {1'b1};
      illegal_bins non_zero = {1'b0};
    }

    // -------------------------------------------------------------------------
    // 3. Valid Cross Coverages (VPlan Section 6.2)
    // -------------------------------------------------------------------------
    cx_cat_x_enables: cross cp_ltsm_category, cp_enables iff (cov_tr.RST_n) {
      illegal_bins bad_reset   = binsof(cp_ltsm_category.RESET)       && !binsof(cp_enables.idle_00000);
      illegal_bins bad_inact   = binsof(cp_ltsm_category.INACTIVE)    && !binsof(cp_enables.idle_00000);
      illegal_bins bad_vtrain  = binsof(cp_ltsm_category.VALID_TRAIN) && !binsof(cp_enables.idle_00000) && !binsof(cp_enables.vchk_only);
      illegal_bins bad_perlane = binsof(cp_ltsm_category.PER_LANE_ID) && !binsof(cp_enables.idle_00000) && !binsof(cp_enables.cmp_only);
      illegal_bins bad_lfsr    = binsof(cp_ltsm_category.DATA_LFSR)   && !binsof(cp_enables.idle_00000) && !binsof(cp_enables.lfsr_cmp);
      illegal_bins bad_active  = binsof(cp_ltsm_category.ACTIVE)      && !binsof(cp_enables.idle_00000) && !binsof(cp_enables.act_x16) &&
                                                                         !binsof(cp_enables.act_low8)   && !binsof(cp_enables.act_high8);
    }

    cx_cat_x_mode_selects: cross cp_ltsm_category, cp_mode_selects iff (cov_tr.RST_n) {
      illegal_bins bad_perlane = binsof(cp_ltsm_category.PER_LANE_ID) && !binsof(cp_mode_selects.per_lane_10);
      illegal_bins bad_lfsr    = binsof(cp_ltsm_category.DATA_LFSR)   && !binsof(cp_mode_selects.data_lfsr_01);
      illegal_bins bad_reset   = binsof(cp_ltsm_category.RESET)       && !binsof(cp_mode_selects.default_00);
      illegal_bins bad_vtrain  = binsof(cp_ltsm_category.VALID_TRAIN) && !binsof(cp_mode_selects.default_00);
      illegal_bins bad_active  = binsof(cp_ltsm_category.ACTIVE)      && !binsof(cp_mode_selects.default_00);
      illegal_bins bad_inact   = binsof(cp_ltsm_category.INACTIVE)    && !binsof(cp_mode_selects.default_00);
    }

    cx_cat_x_valid_detected: cross cp_ltsm_category, cp_vld_det iff (cov_tr.RST_n) {
      illegal_bins reset_vld_det = binsof(cp_ltsm_category.RESET) && binsof(cp_vld_det.one);
    }

    cx_active_width_x_deser: cross cp_latched_width, cp_active_out
        iff (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE && (cov_tr.Vchk_EN || cov_tr.Valid_Detected)) {
      illegal_bins bad_x16   = binsof(cp_latched_width.x16)     && !binsof(cp_active_out.x16_1111);
      illegal_bins bad_low8  = binsof(cp_latched_width.low_x8)  && !binsof(cp_active_out.low_1110);
      illegal_bins bad_high8 = binsof(cp_latched_width.high_x8) && !binsof(cp_active_out.high_1101);
      illegal_bins bad_ill   = binsof(cp_latched_width.illegal) && !binsof(cp_active_out.off_0000);
    }

    cx_cat_x_term: cross cp_ltsm_category, cp_term_pulses iff (cov_tr.RST_n);

    cx_bringup_arm_x_valid_edge: cross cp_bringup_cat, cp_pre_armed, cp_valid_edge
        iff (cov_tr.RST_n && is_bringup);

    cx_bringup_test_resp_x_term: cross cp_bringup_cat, cp_test_resp_bu, cp_rel_term_bu
        iff (cov_tr.RST_n && is_bringup);

    cx_width_upd_context: cross cp_upd_ctx, cp_upd_width_class
        iff (cov_tr.Width_Degrade_Update);

    // -------------------------------------------------------------------------
    // 4. Directed Corner-Event Coverpoints (VPlan Section 6.3)
    // -------------------------------------------------------------------------
    cp_corner_b2b_detec_succ: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE &&
                                          width_valid && cov_tr.Valid_Detected && cov_tr.Detec_succ) {
      bins hit = {1'b1};
    }

    cp_corner_b2b_valid_err: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE &&
                                         width_valid && cov_tr.Valid_Detected && cov_tr.Valid_Frame_Error) {
      bins hit = {1'b1};
    }

    cp_corner_cycle0_active_legal: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE &&
                                               prev_state != _ACTIVE && cov_tr.Valid_Detected && width_valid) {
      bins hit = {1'b1};
    }

    cp_corner_cycle0_active_illegal: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State == _ACTIVE &&
                                                 prev_state != _ACTIVE && cov_tr.Valid_Detected && !width_valid) {
      bins hit = {1'b1};
    }

    cp_corner_state_chg_tr_bringup: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State != prev_state &&
                                                is_bringup && cov_tr.Test_Resp) {
      bins hit = {1'b1};
    }

    cp_corner_state_chg_tr_other: coverpoint (cov_tr.RST_n && cov_tr.LTSM_State != prev_state &&
                                              !is_bringup && cov_tr.Test_Resp) {
      bins hit = {1'b1};
    }

    cp_corner_abort_active_to_other: coverpoint (cov_tr.RST_n && prev_state == _ACTIVE &&
                                                 cov_tr.LTSM_State != _ACTIVE && prev_chunk && !prev_term) {
      bins hit = {1'b1};
    }

    cp_corner_abort_bringup_to_active: coverpoint (cov_tr.RST_n && prev_was_bringup &&
                                                   cov_tr.LTSM_State == _ACTIVE && prev_chunk && !prev_term) {
      bins hit = {1'b1};
    }

    cp_corner_abort_bringup_to_other: coverpoint (cov_tr.RST_n && prev_was_bringup &&
                                                  cov_tr.LTSM_State != prev_state &&
                                                  cov_tr.LTSM_State != _ACTIVE && prev_chunk && !prev_term) {
      bins hit = {1'b1};
    }

    cp_corner_bringup_term_with_valid: coverpoint (cov_tr.RST_n && is_bringup && rel_term && cov_tr.Valid_Detected) {
      bins hit = {1'b1};
    }

    cp_corner_same_cycle_tr_valid_unarmed: coverpoint (cov_tr.RST_n && is_bringup && !eff_armed &&
                                                       cov_tr.Test_Resp && cov_tr.Valid_Detected) {
      bins hit = {1'b1};
    }

    cp_corner_mid_window_redundant_tr: coverpoint (cov_tr.RST_n && is_bringup && eff_chunk &&
                                                   !rel_term && cov_tr.Test_Resp) {
      bins hit = {1'b1};
    }
  endgroup : Enable_Generator_MBRX_cg

  function new(string name = "Enable_Generator_MBRX_subscriber", uvm_component parent = null);
    super.new(name, parent);
    Enable_Generator_MBRX_cg = new();
  endfunction : new

  function void write(Enable_Generator_MBRX_sequence_item t);
    bit next_chunk, next_armed, vld_rise;

    if (t == null) begin
      `uvm_error("ENABLE_GENERATOR_MBRX_COV", "Received a null transaction")
      return;
    end

    // Skip pre-stimulus T0 item before driver drives RST_n
    if ($isunknown(t.RST_n)) return;

    cov_tr = t;

    is_valid_train = (t.LTSM_State inside {
      _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF, _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF
    });
    is_per_lane_id = (t.LTSM_State inside {_MBINIT_REVERSALMB, _MBINIT_REPAIRMB});
    is_data_lfsr   = (t.LTSM_State inside {
      _MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
      _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED
    });
    is_bringup     = is_valid_train || is_per_lane_id || is_data_lfsr;

    test_end       = t.Valid_Frame_Error || t.Detec_succ;
    rel_term       = is_valid_train ? test_end : ((is_per_lane_id || is_data_lfsr) ? t.Comparison_Done : 1'b0);
    width_valid    = (width_reg inside {3'b011, 3'b001, 3'b010});

    eff_chunk      = (t.LTSM_State != prev_state) ? 1'b0 : prev_chunk;
    eff_armed      = (t.LTSM_State != prev_state) ? 1'b0 : prev_armed;

    valid_edge     = {prev_valid, t.Valid};
    term_vec       = {t.Detec_succ, t.Valid_Frame_Error, t.Comparison_Done};
    mode_vec       = {t.Comparison_Type, t.LFSR_SEL};
    en_vec         = {t.Vchk_EN, t.Descr_EN, t.Data_Comparator_EN, t.Deserializer_EN1, t.Deserializer_EN2};
    active_out_vec = {t.Vchk_EN, t.Descr_EN, t.Deserializer_EN1, t.Deserializer_EN2};

    // Classify pre-reset context for hardware reset coverage
    if (prev_chunk && prev_state == _ACTIVE)      rst_ctx = 2'd2;
    else if (prev_chunk && prev_was_bringup)      rst_ctx = 2'd1;
    else if (prev_armed && prev_was_bringup)      rst_ctx = 2'd3;
    else                                          rst_ctx = 2'd0;

    // Classify Width_Degrade_Update context
    if (!t.RST_n || t.LTSM_State == _RESET)                                upd_ctx = 2'd3;
    else if (eff_chunk && (test_end || t.Comparison_Done))                 upd_ctx = 2'd2;
    else if (eff_chunk)                                                    upd_ctx = 2'd1;
    else                                                                   upd_ctx = 2'd0;

    Enable_Generator_MBRX_cg.sample();

    // Advance black-box tracking state for the next cycle
    if (!t.RST_n) begin
      prev_valid       = 1'b0;
      prev_chunk       = 1'b0;
      prev_armed       = 1'b0;
      prev_term        = 1'b0;
      prev_was_bringup = 1'b0;
      prev_state       = _RESET;
      width_reg        = 3'b011;
    end else begin
      vld_rise   = (t.LTSM_State != _RESET) && !prev_valid && t.Valid;
      next_chunk = 1'b0;
      next_armed = 1'b0;

      if (is_valid_train) begin
        next_chunk = eff_armed && (vld_rise || eff_chunk) && !test_end;
        next_armed = test_end ? 1'b0 : (t.Test_Resp || eff_armed);
      end else if (is_per_lane_id || is_data_lfsr) begin
        next_chunk = eff_armed && (vld_rise || eff_chunk) && !t.Comparison_Done;
        next_armed = t.Comparison_Done ? 1'b0 : (t.Test_Resp || eff_armed);
      end else if (t.LTSM_State == _ACTIVE && width_valid) begin
        next_chunk = vld_rise || (eff_chunk && !test_end);
      end

      if (t.LTSM_State == _RESET)
        width_reg = 3'b011;
      else if (t.Width_Degrade_Update && !(eff_chunk && !(test_end || t.Comparison_Done)))
        width_reg = t.Width_Degrade;

      prev_valid       = t.Valid;
      prev_chunk       = next_chunk;
      prev_armed       = next_armed;
      prev_term        = (t.LTSM_State == _ACTIVE) ? test_end : rel_term;
      prev_was_bringup = is_bringup;
      prev_state       = t.LTSM_State;
    end
  endfunction : write

endclass : Enable_Generator_MBRX_subscriber

`endif // ENABLE_GENERATOR_MBRX_SUBSCRIBER_SVH
