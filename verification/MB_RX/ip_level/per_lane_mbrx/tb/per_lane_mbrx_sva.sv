`ifndef PER_LANE_MBRX_SVA_SV
`define PER_LANE_MBRX_SVA_SV

module per_lane_mbrx_sva (per_lane_mbrx_if vif);
  import per_lane_mbrx_pkg::*;

  // Track active operational width to verify disabled lanes in degraded width modes
  logic [WIDTH_DEGRADE_LENGTH-1:0] active_width;
  bit                              test_in_progress;

  always_ff @(posedge vif.CLK or negedge vif.RST_n) begin
    if (!vif.RST_n || vif.LTSM_State==_RESET) begin
      active_width     <= All_Lanes;
      test_in_progress <= 1'b0;
    end else begin
      if (vif.LTSM_State == RESET)
        active_width <= All_Lanes;
      else if (vif.Width_Degrade_Update && !test_in_progress)
        active_width <= vif.Width_Degrade;

      if (vif.Comparison_EN)
        test_in_progress <= 1'b1;
      else
        test_in_progress <= 1'b0;
    end
  end

  // ===========================================================================
  // 1 & 4. Faulty_Lanes are 0 whenever Comparison_Done is 0
  // ===========================================================================
  property p_faulty_lanes_zero_when_not_done;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      (!vif.Comparison_Done) |-> (vif.Faulty_Lanes == '0);
  endproperty

  a_faulty_lanes_zero_when_not_done: assert property (p_faulty_lanes_zero_when_not_done);
  c_faulty_lanes_zero_when_not_done: cover  property (p_faulty_lanes_zero_when_not_done);

  // ===========================================================================
  // 2. Comparison_EN is deasserted after Comparison_Done is asserted
  // ===========================================================================
  property p_deassert_en_after_done;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      $rose(vif.Comparison_Done) |-> ##[0:1] !vif.Comparison_EN;
  endproperty

  a_deassert_en_after_done: assert property (p_deassert_en_after_done);
  c_deassert_en_after_done: cover  property (p_deassert_en_after_done);

  // ===========================================================================
  // 3a. Comparison_Type doesn't change mid-test
  // ===========================================================================
  property p_comparison_type_stable_midtest;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      (vif.Comparison_EN && $past(vif.Comparison_EN) && $past(vif.RST_n) && ($past(vif.LTSM_State != _RESET))) |->
        $stable(vif.Comparison_Type);
  endproperty

  a_comparison_type_stable_midtest: assert property (p_comparison_type_stable_midtest);
  c_comparison_type_stable_midtest: cover  property (p_comparison_type_stable_midtest);

  // ===========================================================================
  // 3b. Error_Threshold doesn't change mid-test during LFSR mode (Comparison_Type == 0)
  // ===========================================================================
  property p_error_threshold_stable_midtest;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      (vif.Comparison_EN && $past(vif.Comparison_EN) && $past(vif.RST_n) && !vif.Comparison_Type && ($past(vif.LTSM_State != _RESET)) )|->
        $stable(vif.Error_Threshold);
  endproperty

  a_error_threshold_stable_midtest: assert property (p_error_threshold_stable_midtest);
  c_error_threshold_stable_midtest: cover  property (p_error_threshold_stable_midtest);

  // ===========================================================================
  // 3c. Lanes_IDs don't change mid-test during Per-Lane ID mode (Comparison_Type == 1)
  // ===========================================================================
  property p_lanes_ids_stable_midtest;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      (vif.Comparison_EN && $past(vif.Comparison_EN) && vif.Comparison_Type && $past(vif.RST_n) && ($past(vif.LTSM_State != _RESET)) ) |->
        $stable(vif.Lanes_IDs);
  endproperty

  a_lanes_ids_stable_midtest: assert property (p_lanes_ids_stable_midtest);
  c_lanes_ids_stable_midtest: cover  property (p_lanes_ids_stable_midtest);

  // ===========================================================================
  // 5a. Per-Lane ID Exact Latency (2048 Cycles)
  // ===========================================================================
  property p_lane_id_exact_latency;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      ($rose(vif.Comparison_EN) && vif.Comparison_Type) |->
        (vif.Comparison_EN && !vif.Comparison_Done)[*2047] ##1 (vif.Comparison_EN) |=> vif.Comparison_Done;
  endproperty

  a_lane_id_exact_latency: assert property (p_lane_id_exact_latency);
  c_lane_id_exact_latency: cover  property (p_lane_id_exact_latency);

  // ===========================================================================
  // 5b. LFSR Exact Latency (4096 Cycles)
  // ===========================================================================
  property p_lfsr_exact_latency;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      ($rose(vif.Comparison_EN) && !vif.Comparison_Type) |->
        (vif.Comparison_EN && !vif.Comparison_Done)[*4095] ##1 (vif.Comparison_EN) |=> vif.Comparison_Done;
  endproperty

  a_lfsr_exact_latency: assert property (p_lfsr_exact_latency);
  c_lfsr_exact_latency: cover  property (p_lfsr_exact_latency);

  // ===========================================================================
  // 6a. Degraded-Mode Disabled Lanes Forced Faulty (Lower x8: 3'b001)
  // ===========================================================================
  property p_degraded_lsb_disabled_lanes_faulty;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      ($rose(vif.Comparison_Done) && (active_width == 3'b001)) |->
        (vif.Faulty_Lanes[15:8] == 8'hFF);
  endproperty

  a_degraded_lsb_disabled_lanes_faulty: assert property (p_degraded_lsb_disabled_lanes_faulty);
  c_degraded_lsb_disabled_lanes_faulty: cover  property (p_degraded_lsb_disabled_lanes_faulty);

  // ===========================================================================
  // 6b. Degraded-Mode Disabled Lanes Forced Faulty (Upper x8: 3'b010)
  // ===========================================================================
  property p_degraded_msb_disabled_lanes_faulty;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      ($rose(vif.Comparison_Done) && (active_width == 3'b010)) |->
        (vif.Faulty_Lanes[7:0] == 8'hFF);
  endproperty

  a_degraded_msb_disabled_lanes_faulty: assert property (p_degraded_msb_disabled_lanes_faulty);
  c_degraded_msb_disabled_lanes_faulty: cover  property (p_degraded_msb_disabled_lanes_faulty);

  // ===========================================================================
  // 7. Legal Width_Degrade Encoding
  // ===========================================================================
  property p_legal_width_degrade_encoding;
    @(posedge vif.CLK) disable iff (!vif.RST_n || vif.LTSM_State==_RESET)
      vif.Width_Degrade_Update |-> (vif.Width_Degrade inside {3'b001, 3'b010, 3'b011});
  endproperty

  a_legal_width_degrade_encoding: assert property (p_legal_width_degrade_encoding);
  c_legal_width_degrade_encoding: cover  property (p_legal_width_degrade_encoding);

  // ===========================================================================
  // 8. LTSM Reset Gating 
  // ===========================================================================
  property p_ltsm_reset_gating;
    @(posedge vif.CLK) disable iff (!vif.RST_n)
      (vif.LTSM_State == RESET) |-> !vif.Comparison_EN;
  endproperty

  a_ltsm_reset_gating: assert property (p_ltsm_reset_gating);
  c_ltsm_reset_gating: cover  property (p_ltsm_reset_gating);

endmodule

`endif // PER_LANE_MBRX_SVA_SV
