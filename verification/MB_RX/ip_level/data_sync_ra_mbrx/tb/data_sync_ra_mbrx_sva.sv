
`ifndef DATA_SYNC_RA_MBRX_SVA_SV
`define DATA_SYNC_RA_MBRX_SVA_SV

// =============================================================================
// Black-box SVA checker for Data_Sync_RA_MBRX (ports only)
//
// Handshake timing seen at the ports (fast_clk sampling):
//   * The source is free (a new Req_Src is accepted) after reset release,
//     or from the 3rd fast_clk edge after Req_Syn falls (2-FF ack
//     synchronizer + edge detect + req clear).
//   * An accepted request raises Req_Syn after 2 slow_clk edges.
//
// Assumptions:
//   * fast_clk is faster than slow_clk; their rising edges never coincide.
//   * Single-domain resets (only fast_reset OR only slow_reset) are out of
//     scope; cross-domain properties are disabled while either reset is
//     asserted.
// =============================================================================
module data_sync_ra_mbrx_sva #(
  parameter int WIDTH       = 16
)(
  input logic                 fast_clk,
  input logic                 slow_clk,
  input logic                 fast_reset,
  input logic                 slow_reset,
  input logic                 Req_Src,
  input logic                 Req_Syn,
  input logic [WIDTH-1:0]     fast_data,
  input logic [WIDTH-1:0]     slow_data
);

  // ------------------------------------------------------------
  // Helper sequence: source becomes free (ready to accept Req_Src)
  // ------------------------------------------------------------
  sequence s_src_free;
    $rose(fast_reset && slow_reset) or ($fell(Req_Syn) ##3 1'b1);
  endsequence

  // ============================================================
  // 1. Asynchronous reset checks
  // ============================================================

  // fast_reset clears the destination data.
  always_comb begin
    if (!fast_reset) begin
      a_fast_rst_slow_data: assert final (slow_data == '0)
        else $error("SVA: slow_data is not zero while fast_reset is active");
      c_fast_rst_slow_data: cover final (slow_data == '0);
    end
  end

  // slow_reset clears the synchronized request.
  always_comb begin
    if (!slow_reset) begin
      a_slow_rst_req_syn: assert final (Req_Syn == 1'b0)
        else $error("SVA: Req_Syn is not zero while slow_reset is active");
      c_slow_rst_req_syn: cover final (Req_Syn == 1'b0);
    end
  end

  // ============================================================
  // 2. Reset release
  // ============================================================

  // Req_Syn cannot assert within 2 slow cycles after
  // slow_reset is released (synchronizer depth).
  property p_no_req_syn_after_slow_rst;
    @(posedge slow_clk)
    disable iff (slow_reset !== 1'b1)
      $rose(slow_reset) |-> (!Req_Syn)[*2];
  endproperty

  a_no_req_syn_after_slow_rst:
    assert property (p_no_req_syn_after_slow_rst)
    else $error("SVA: Req_Syn asserted too early after slow_reset release");
  c_no_req_syn_after_slow_rst:
    cover property (p_no_req_syn_after_slow_rst);

  // ============================================================
  // 3. Req_Syn pulse shape
  // ============================================================

  // Req_Syn must be asserted for exactly one slow-clock cycle.
  property p_req_syn_one_cycle;
    @(posedge slow_clk)
    disable iff (slow_reset !== 1'b1)
      $rose(Req_Syn) |=> !Req_Syn;
  endproperty

  a_req_syn_one_cycle:
    assert property (p_req_syn_one_cycle)
    else $error("SVA: Req_Syn stayed high for more than one slow-clock cycle");
  c_req_syn_one_cycle:
    cover property (p_req_syn_one_cycle);

  // Lower bound on spacing between consecutive Req_Syn pulses.
  property p_req_syn_min_spacing;
    @(posedge slow_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      $rose(Req_Syn) |=> (!Req_Syn)[*2];
  endproperty

  a_req_syn_min_spacing:
    assert property (p_req_syn_min_spacing)
    else $error("SVA: Consecutive Req_Syn pulses occurred too close together");
  c_req_syn_min_spacing:
    cover property (p_req_syn_min_spacing);

  // ============================================================
  // 4. Request delivery (no lost request, bounded latency,
  //    correct data at delivery)
  // ============================================================

  // An accepted request must raise Req_Syn within 2
  // slow_clk edges, carrying the accepted fast_data on slow_data.
  property p_req_delivered;
    logic [WIDTH-1:0] d;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      (s_src_free ##0 (Req_Src[->1], d = fast_data))
        |=> @(posedge slow_clk) ##[1:3] ($rose(Req_Syn) && slow_data == d);
  endproperty

  a_req_delivered:
    assert property (p_req_delivered)
    else $error("SVA: Accepted request not delivered in time or with wrong data");
  c_req_delivered:
    cover property (p_req_delivered);

  // slow_data must be stable on the slow-clock edge where
  // Req_Syn is observed rising.
  property p_slow_data_stable_on_req_syn;
    @(posedge slow_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      $rose(Req_Syn) |-> $stable(slow_data);
  endproperty

  a_slow_data_stable_on_req_syn:
    assert property (p_slow_data_stable_on_req_syn)
    else $error("SVA: slow_data changed when Req_Syn was asserted");
  c_slow_data_stable_on_req_syn:
    cover property (p_slow_data_stable_on_req_syn);

  // ============================================================
  // 5. No spurious / duplicate Req_Syn
  // ============================================================

  // While the source is free, Req_Syn must stay low until a new
  // request is accepted.
  property p_no_spurious_req_syn;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      s_src_free |-> (!Req_Syn until_with Req_Src);
  endproperty

  a_no_spurious_req_syn:
    assert property (p_no_spurious_req_syn)
    else $error("SVA: Req_Syn asserted without a new accepted request");
  c_no_spurious_req_syn:
    cover property (p_no_spurious_req_syn);

  // ============================================================
  // 6. Data capture and hold (busy requests ignored)
  // ============================================================

  // Accepted fast_data is captured on the next fast_clk edge and
  // held on slow_data for the whole transfer, until the ack returns
  // (3rd fast_clk edge after Req_Syn falls). Any Req_Src during
  // this window is ignored.
  property p_data_held_until_ack;
    logic [WIDTH-1:0] d;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      (s_src_free ##0 (Req_Src[->1], d = fast_data))
        |=> (slow_data == d) throughout ($fell(Req_Syn)[->1] ##3 1'b1);
  endproperty

  a_data_held_until_ack:
    assert property (p_data_held_until_ack)
    else $error("SVA: slow_data not captured or overwritten during a transfer");
  c_data_held_until_ack:
    cover property (p_data_held_until_ack);

  // While the source is free, slow_data must not change until a
  // new request is accepted.
  property p_no_change_when_idle;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      s_src_free |-> ($stable(slow_data) until_with Req_Src);
  endproperty

  a_no_change_when_idle:
    assert property (p_no_change_when_idle)
    else $error("SVA: slow_data changed without an accepted Req_Src");
  c_no_change_when_idle:
    cover property (p_no_change_when_idle);

  // Busy request with new data immediately after acceptance is
  // ignored.
  property p_busy_req_ignored;
    logic [WIDTH-1:0] d;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      (s_src_free ##0 (Req_Src[->1], d = fast_data) ##1 (Req_Src && fast_data != d))
        |=> (slow_data == d);
  endproperty

  a_busy_req_ignored:
    assert property (p_busy_req_ignored)
    else $error("SVA: Busy Req_Src was not ignored");
  c_busy_req_ignored:
    cover property (p_busy_req_ignored);

  // Req_Src asserted while Req_Syn is high (source still busy)
  // is ignored.
  property p_busy_req_during_req_syn;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      (Req_Syn && Req_Src) |=> $stable(slow_data);
  endproperty

  a_busy_req_during_req_syn:
    assert property (p_busy_req_during_req_syn)
    else $error("SVA: Req_Src was not ignored while Req_Syn was active");
  c_busy_req_during_req_syn:
    cover property (p_busy_req_during_req_syn);

  // ============================================================
  // 7. Req_Src held high -> new transfer right after ack
  // ============================================================

  property p_held_high_retrigger;
    logic [WIDTH-1:0] d;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1 || slow_reset !== 1'b1)
      ($fell(Req_Syn) ##1 (Req_Src[*3], d = fast_data))
        |=> (slow_data == d);
  endproperty

  a_held_high_retrigger:
    assert property (p_held_high_retrigger)
    else $error("SVA: Held Req_Src did not start a new transfer after ack");
  c_held_high_retrigger:
    cover property (p_held_high_retrigger);

  // ============================================================
  // 8. Known-value (No X/Z) checks outside reset
  // ============================================================

  property p_known_slow_data;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1)
      !$isunknown(slow_data);
  endproperty

  a_known_slow_data:
    assert property (p_known_slow_data)
    else $error("SVA: slow_data contains X/Z while fast_reset is deasserted");

  property p_known_req_syn;
    @(posedge slow_clk)
    disable iff (slow_reset !== 1'b1)
      !$isunknown(Req_Syn);
  endproperty

  a_known_req_syn:
    assert property (p_known_req_syn)
    else $error("SVA: Req_Syn is X/Z while slow_reset is deasserted");

  property p_known_inputs;
    @(posedge fast_clk)
    disable iff (fast_reset !== 1'b1)
      !$isunknown({Req_Src, fast_data});
  endproperty

  a_known_inputs:
    assert property (p_known_inputs)
    else $error("SVA: Req_Src/fast_data contain X/Z while fast_reset is deasserted");

endmodule

`endif
