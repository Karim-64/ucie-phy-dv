`timescale 1ns/1ps
// ==============================================================================
// SystemVerilog Assertions (SVA) Bind Module for Enable_Generator_MBRX
// ------------------------------------------------------------------------------
// Bound to Enable_Generator_MBRX in tb/tb_top.sv (vertical-reuse ready).
// Implements all 14 protocol assertions from VPlan Section 7 plus cover
// directives, depending strictly on Enable_Generator_MBRX_pkg.
// ==============================================================================
module Enable_Generator_MBRX_sva
  import Enable_Generator_MBRX_pkg::*;
#(
  parameter NUM_LANES    = 16,
  parameter FRAME_LENGTH = 8
) (
  input logic       CLK,
  input logic       RST_n,
  input logic [4:0] LTSM_State,
  input logic [2:0] Width_Degrade,
  input logic       Width_Degrade_Update,
  input logic       Valid,
  input logic       Comparison_Done,
  input logic       Valid_Frame_Error,
  input logic       Detec_succ,
  input logic       Test_Resp,
  input logic       Vchk_EN,
  input logic       Descr_EN,
  input logic       Deserializer_EN1,
  input logic       Deserializer_EN2,
  input logic       Data_Comparator_EN,
  input logic       Valid_Detected,
  input logic       Comparison_Type,
  input logic       LFSR_SEL
);

  // ============================================================================
  // Black-Box Helper Wires & Tracking Flops (zero internal DUT hierarchy refs)
  // ============================================================================
  logic [7:0] all_outputs;
  logic       is_valid_train;
  logic       is_per_lane_id;
  logic       is_data_lfsr;
  logic       test_end;
  logic       any_enable;

  assign all_outputs    = {Vchk_EN, Descr_EN, Deserializer_EN1, Deserializer_EN2,
                           Data_Comparator_EN, Valid_Detected, Comparison_Type, LFSR_SEL};
  assign is_valid_train = (LTSM_State inside {
                            _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF,
                            _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF
                          });
  assign is_per_lane_id = (LTSM_State inside {_MBINIT_REVERSALMB, _MBINIT_REPAIRMB});
  assign is_data_lfsr   = (LTSM_State inside {
                            _MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
                            _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED
                          });
  assign test_end       = Valid_Frame_Error || Detec_succ;
  assign any_enable     = Vchk_EN || Descr_EN || Data_Comparator_EN || Deserializer_EN1 || Deserializer_EN2;

  // Black-box tracking flops for edge detection, state change, and latched width
  logic       valid_prev;
  logic [4:0] prev_ltsm_state;
  logic       sva_window_prev;
  logic [2:0] sva_width_reg;
  logic       sva_width_valid;
  logic       sva_eff_window;
  logic       sva_busy;

  assign sva_width_valid = (sva_width_reg == 3'b011) || (sva_width_reg == 3'b001) || (sva_width_reg == 3'b010);
  assign sva_eff_window  = (LTSM_State != prev_ltsm_state) ? 1'b0 : sva_window_prev;
  assign sva_busy        = sva_eff_window && !(test_end || Comparison_Done);

  always_ff @(posedge CLK or negedge RST_n) begin
    if (!RST_n) begin
      valid_prev      <= 1'b0;
      prev_ltsm_state <= _RESET;
      sva_window_prev <= 1'b0;
      sva_width_reg   <= 3'b011;
    end else begin
      valid_prev      <= Valid;
      prev_ltsm_state <= LTSM_State;
      sva_window_prev <= (Vchk_EN || Data_Comparator_EN);
      if (LTSM_State == _RESET)
        sva_width_reg <= 3'b011;
      else if (Width_Degrade_Update && !sva_busy)
        sva_width_reg <= Width_Degrade;
    end
  end

  // Default sampling clock & reset/uninitialized disable condition
  default clocking cb @(posedge CLK);
  endclocking

  default disable iff (RST_n !== 1'b1);

  // ============================================================================
  // 1. Global X-Check & Reset Assertions
  // ============================================================================

  // [1] No X/Z on any of the 8 outputs during normal operation
  property p_no_x_outputs;
    !$isunknown(all_outputs);
  endproperty
  a_no_x_outputs: assert property (p_no_x_outputs)
    else $error("[EG_SVA] Unknown (X/Z) detected on DUT outputs: 0x%0h", all_outputs);

  // [2] Active-low async hardware reset forces all 8 outputs to 0 (Bug #0)
  property p_async_reset_all_zero;
    disable iff ($isunknown(RST_n))
    (RST_n === 1'b0) |-> (all_outputs === 8'h00);
  endproperty
  a_async_reset_all_zero: assert property (p_async_reset_all_zero)
    else $error("[EG_SVA] Non-zero outputs during RST_n=0: 0x%0h (state=0x%0h)", all_outputs, LTSM_State);

  // [3] Protocol reset state (_RESET) forces all 8 outputs (incl. Valid_Detected) to 0 (#2-BUG)
  property p_ltsm_reset_all_zero;
    (LTSM_State == _RESET) |-> (all_outputs === 8'h00);
  endproperty
  a_ltsm_reset_all_zero: assert property (p_ltsm_reset_all_zero)
    else $error("[EG_SVA] Non-zero outputs during LTSM_State=_RESET: 0x%0h", all_outputs);

  // ============================================================================
  // 2. Edge Detector & Static Mode-Select Assertions
  // ============================================================================

  // [4] Exact 0-cycle Valid_Detected rising-edge pulse masked in _RESET
  property p_valid_detected_exact;
    Valid_Detected === ((LTSM_State != _RESET) && Valid && !valid_prev);
  endproperty
  a_valid_detected_exact: assert property (p_valid_detected_exact)
    else $error("[EG_SVA] Valid_Detected mismatch: act=%0b exp=%0b (Valid=%0b prev=%0b state=0x%0h)",
                Valid_Detected, ((LTSM_State != _RESET) && Valid && !valid_prev), Valid, valid_prev, LTSM_State);

  // [5] Static Comparison_Type decode (PER_LANE_ID only)
  property p_static_comp_type;
    Comparison_Type === is_per_lane_id;
  endproperty
  a_static_comp_type: assert property (p_static_comp_type)
    else $error("[EG_SVA] Comparison_Type mismatch: act=%0b exp=%0b (state=0x%0h)",
                Comparison_Type, is_per_lane_id, LTSM_State);

  // [6] Static LFSR_SEL decode (DATA_LFSR only)
  property p_static_lfsr_sel;
    LFSR_SEL === is_data_lfsr;
  endproperty
  a_static_lfsr_sel: assert property (p_static_lfsr_sel)
    else $error("[EG_SVA] LFSR_SEL mismatch: act=%0b exp=%0b (state=0x%0h)",
                LFSR_SEL, is_data_lfsr, LTSM_State);

  // ============================================================================
  // 3. State-Exclusivity & Enable-Coupling Assertions
  // ============================================================================

  // [7] Vchk_EN strictly restricted to _ACTIVE and 4 VALID_TRAIN states (Bug #4)
  property p_vchk_state_exclusivity;
    Vchk_EN |-> (is_valid_train || (LTSM_State == _ACTIVE));
  endproperty
  a_vchk_state_exclusivity: assert property (p_vchk_state_exclusivity)
    else $error("[EG_SVA] Vchk_EN asserted in forbidden state 0x%0h", LTSM_State);

  // [8] Deserializer_EN1/2 asserted only in _ACTIVE alongside Vchk_EN and Descr_EN (Hazard #6)
  property p_deser_active_only;
    (Deserializer_EN1 || Deserializer_EN2) |-> ((LTSM_State == _ACTIVE) && Vchk_EN && Descr_EN);
  endproperty
  a_deser_active_only: assert property (p_deser_active_only)
    else $error("[EG_SVA] Deserializer_EN1/2=%0b%0b outside active window (state=0x%0h Vchk=%0b Descr=%0b)",
                Deserializer_EN1, Deserializer_EN2, LTSM_State, Vchk_EN, Descr_EN);

  // [9] Data_Comparator_EN asserted only in PER_LANE_ID and DATA_LFSR states
  property p_data_comp_states_only;
    Data_Comparator_EN |-> (is_per_lane_id || is_data_lfsr);
  endproperty
  a_data_comp_states_only: assert property (p_data_comp_states_only)
    else $error("[EG_SVA] Data_Comparator_EN asserted in forbidden state 0x%0h", LTSM_State);

  // [10] Descr_EN coupled with _ACTIVE Vchk_EN or DATA_LFSR Data_Comparator_EN
  property p_descr_coupling;
    Descr_EN |-> (((LTSM_State == _ACTIVE) && Vchk_EN) || (is_data_lfsr && Data_Comparator_EN));
  endproperty
  a_descr_coupling: assert property (p_descr_coupling)
    else $error("[EG_SVA] Descr_EN coupling violation (state=0x%0h Vchk=%0b CmpEn=%0b)",
                LTSM_State, Vchk_EN, Data_Comparator_EN);

  // ============================================================================
  // 4. Zero-Cycle Termination, B2B Rollover, & State-Change Teardown Assertions
  // ============================================================================

  // [11] Bring-Up 0-cycle termination (never rolls over on Valid_Detected)
  property p_bringup_term_0cycle;
    ((is_valid_train && test_end) |-> !Vchk_EN) and
    (((is_per_lane_id || is_data_lfsr) && Comparison_Done) |-> (!Data_Comparator_EN && !Descr_EN));
  endproperty
  a_bringup_term_0cycle: assert property (p_bringup_term_0cycle)
    else $error("[EG_SVA] Bring-Up enable failed 0-cycle termination (state=0x%0h)", LTSM_State);

  // [12] _ACTIVE gapped termination drops all enables in 0 cycles (Hazard #6)
  property p_active_gapped_term_0cycle;
    ((LTSM_State == _ACTIVE) && test_end && !Valid_Detected) |->
      !(Vchk_EN || Descr_EN || Deserializer_EN1 || Deserializer_EN2);
  endproperty
  a_active_gapped_term_0cycle: assert property (p_active_gapped_term_0cycle)
    else $error("[EG_SVA] _ACTIVE enables lingered on gapped termination (Vchk=%0b Descr=%0b Deser=%0b%0b)",
                Vchk_EN, Descr_EN, Deserializer_EN1, Deserializer_EN2);

  // [13] _ACTIVE zero-gap B2B rollover keeps enables continuously asserted (Bug #3)
  property p_active_b2b_no_bubble;
    ((LTSM_State == _ACTIVE) && sva_width_valid && test_end && Valid_Detected) |->
      (Vchk_EN && Descr_EN && (Deserializer_EN1 || Deserializer_EN2));
  endproperty
  a_active_b2b_no_bubble: assert property (p_active_b2b_no_bubble)
    else $error("[EG_SVA] Zero-gap B2B _ACTIVE bubble detected (Vchk=%0b Descr=%0b Deser=%0b%0b width=0x%0h)",
                Vchk_EN, Descr_EN, Deserializer_EN1, Deserializer_EN2, sva_width_reg);

  // [14] State-change immediately masks stale enables (except Cycle-0 _ACTIVE entry) (Bug #5C)
  property p_state_change_no_stale;
    ((LTSM_State != prev_ltsm_state) && !((LTSM_State == _ACTIVE) && Valid_Detected)) |-> !any_enable;
  endproperty
  a_state_change_no_stale: assert property (p_state_change_no_stale)
    else $error("[EG_SVA] Stale enable glitch on state change 0x%0h -> 0x%0h (outputs=0x%0h)",
                prev_ltsm_state, LTSM_State, all_outputs);

  // ============================================================================
  // 5. Protocol Cover Directives
  // ============================================================================
  c_async_reset:       cover property (disable iff ($isunknown(RST_n)) (RST_n === 1'b0) && (all_outputs === 8'h00));
  c_valid_train_en:    cover property (is_valid_train && Vchk_EN);
  c_per_lane_id_en:    cover property (is_per_lane_id && Data_Comparator_EN && Comparison_Type);
  c_data_lfsr_en:      cover property (is_data_lfsr && Data_Comparator_EN && Descr_EN && LFSR_SEL);
  c_active_x16_en:     cover property (LTSM_State == _ACTIVE && Vchk_EN && Descr_EN && Deserializer_EN1 && Deserializer_EN2);
  c_active_low8_en:    cover property (LTSM_State == _ACTIVE && Vchk_EN && Descr_EN && Deserializer_EN1 && !Deserializer_EN2);
  c_active_high8_en:   cover property (LTSM_State == _ACTIVE && Vchk_EN && Descr_EN && !Deserializer_EN1 && Deserializer_EN2);
  c_active_b2b:        cover property (LTSM_State == _ACTIVE && sva_width_valid && test_end && Valid_Detected && Vchk_EN);
  c_cycle0_active:     cover property (LTSM_State == _ACTIVE && prev_ltsm_state != _ACTIVE && sva_width_valid && Valid_Detected && Vchk_EN);
  c_state_change_drop: cover property (LTSM_State != prev_ltsm_state && prev_ltsm_state != _RESET && !any_enable);

endmodule : Enable_Generator_MBRX_sva
