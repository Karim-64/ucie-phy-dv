`timescale 1ns/1ps

// =============================================================================
// Module: PriorityRegisterBlock_SBRX_sva
// Description:
//   Pure black-box SystemVerilog Assertions (SVA) derived strictly from the
//   PriorityRegisterBlock_SBRX Black-Box Specification (UCIe 3.0 Rev 1.0 &
//   SB_RX Black-Box Contract). Uses ONLY the 11 external input ports and 7
//   external output ports with zero references to internal RTL signals.
// =============================================================================
module PriorityRegisterBlock_SBRX_sva #(
  parameter int DATA_WIDTH  = 64,
  parameter int CHUNK_WIDTH = 32
) (
  input logic                    lclk,
  input logic                    sys_rst,
  input logic [DATA_WIDTH:0]     completion_pkt_data,
  input logic [DATA_WIDTH:0]     sync_fifo_data,
  input logic [DATA_WIDTH:0]     request_pkt_data,
  input logic                    completion_pkt_empty,
  input logic                    sync_fifo_empty,
  input logic                    request_pkt_empty,
  input logic                    active_flag,
  input logic                    avail_credit,
  input logic                    lp_clk_ack,

  input logic [CHUNK_WIDTH-1:0]  pl_cfg,
  input logic                    pl_cfg_vld,
  input logic                    completion_rd_en,
  input logic                    sync_rd_en,
  input logic                    request_rd_en,
  input logic                    credit_decr,
  input logic                    clk_hs_start
);

  // ---------------------------------------------------------------------------
  // Boundary Helper Expressions
  // ---------------------------------------------------------------------------
  logic ctrl_is_unknown;
  logic any_rd_en;
  logic sync_eligible;
  logic comp_eligible;
  logic req_eligible;
  logic any_src_eligible;
  logic all_outputs_zero;

  assign ctrl_is_unknown = $isunknown({
    sys_rst,
    sync_fifo_empty,
    completion_pkt_empty,
    request_pkt_empty,
    avail_credit,
    active_flag,
    lp_clk_ack
  });

  assign any_rd_en        = sync_rd_en || completion_rd_en || request_rd_en;
  assign sync_eligible    = !sync_fifo_empty && avail_credit;
  assign comp_eligible    = !completion_pkt_empty;
  assign req_eligible     = !request_pkt_empty && avail_credit;
  assign any_src_eligible = sync_eligible || comp_eligible || req_eligible;

  assign all_outputs_zero = (pl_cfg           === '0)   &&
                            (pl_cfg_vld       === 1'b0) &&
                            (sync_rd_en       === 1'b0) &&
                            (completion_rd_en === 1'b0) &&
                            (request_rd_en    === 1'b0) &&
                            (credit_decr      === 1'b0) &&
                            (clk_hs_start     === 1'b0);

  // Boundary history trackers (derived solely from external ports)
  logic past_valid;
  logic sva_chunk2_pending;
  logic sva_stream_synced;

  always_ff @(posedge lclk or negedge sys_rst) begin
    if (!sys_rst) begin
      past_valid         <= 1'b0;
      sva_chunk2_pending <= 1'b0;
      sva_stream_synced  <= 1'b1;
    end else begin
      past_valid <= !ctrl_is_unknown;

      if (ctrl_is_unknown || $isunknown(pl_cfg_vld)) begin
        sva_chunk2_pending <= 1'b0;
        sva_stream_synced  <= 1'b0;
      end else if (pl_cfg_vld === 1'b1) begin
        sva_chunk2_pending <= ~sva_chunk2_pending;
      end else begin
        sva_chunk2_pending <= 1'b0;
        sva_stream_synced  <= 1'b1;
      end
    end
  end

  // ===========================================================================
  // 1. RESET CONTRACT
  // ===========================================================================

  // Immediate asynchronous entry
  always_comb begin
    if (sys_rst === 1'b0) begin
      a_rst_async_outputs_zero: assert final (all_outputs_zero)
        else $error("[SVA][RESET] All 7 outputs must immediately clear to 0 when sys_rst == 0.");
    end
  end

  // Synchronous check while sys_rst == 0
  property p_rst_sync_outputs_zero;
    @(posedge lclk)
    (sys_rst === 1'b0) |-> all_outputs_zero;
  endproperty
  a_rst_sync_outputs_zero: assert property (p_rst_sync_outputs_zero)
    else $error("[SVA][RESET] Outputs must remain 0 while sys_rst == 0.");
  cover property (p_rst_sync_outputs_zero);

  // Clean reset exit: outputs stay 0 until first active lclk edge, and zero ghost chunks leak
  property p_rst_clean_exit_no_ghost;
    @(posedge lclk) disable iff (ctrl_is_unknown)
    $rose(sys_rst)
    |-> all_outputs_zero
    ##1 ((!sys_rst) || (!pl_cfg_vld && !credit_decr && !clk_hs_start))
    ##1 ((!sys_rst) || (!pl_cfg_vld && !credit_decr));
  endproperty
  a_rst_clean_exit_no_ghost: assert property (p_rst_clean_exit_no_ghost)
    else $error("[SVA][RESET] Post-reset ghost output detected before fresh pipeline read latency.");
  cover property (p_rst_clean_exit_no_ghost);

  // ===========================================================================
  // 2. READ-ENABLE PROTOCOL & QUEUE SAFETY
  // ===========================================================================

  // One-hot0 mutual exclusion across the three source read-enables
  property p_rd_en_onehot0;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    $onehot0({sync_rd_en, completion_rd_en, request_rd_en});
  endproperty
  a_rd_en_onehot0: assert property (p_rd_en_onehot0)
    else $error("[SVA][RD_EN] Multiple *_rd_en signals asserted simultaneously.");
  cover property (p_rd_en_onehot0);

  // Every *_rd_en is a 1-cycle pulse followed by at least 1 cycle with no read issue
  property p_rd_en_single_cycle_pulse;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    any_rd_en |=> !any_rd_en;
  endproperty
  a_rd_en_single_cycle_pulse: assert property (p_rd_en_single_cycle_pulse)
    else $error("[SVA][RD_EN] *_rd_en held for more than 1 clock cycle or back-to-back without FIFO read cycle.");
  cover property (p_rd_en_single_cycle_pulse);

  // Empty-queue safety: never read from an empty source
  property p_no_sync_rd_when_empty;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    sync_fifo_empty |=> !sync_rd_en;
  endproperty
  a_no_sync_rd_when_empty: assert property (p_no_sync_rd_when_empty)
    else $error("[SVA][QUEUE_SAFETY] sync_rd_en asserted when sync_fifo_empty was 1.");
  cover property (p_no_sync_rd_when_empty);

  property p_no_comp_rd_when_empty;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    completion_pkt_empty |=> !completion_rd_en;
  endproperty
  a_no_comp_rd_when_empty: assert property (p_no_comp_rd_when_empty)
    else $error("[SVA][QUEUE_SAFETY] completion_rd_en asserted when completion_pkt_empty was 1.");
  cover property (p_no_comp_rd_when_empty);

  property p_no_req_rd_when_empty;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    request_pkt_empty |=> !request_rd_en;
  endproperty
  a_no_req_rd_when_empty: assert property (p_no_req_rd_when_empty)
    else $error("[SVA][QUEUE_SAFETY] request_rd_en asserted when request_pkt_empty was 1.");
  cover property (p_no_req_rd_when_empty);

  // ===========================================================================
  // 3. FIXED-PRIORITY ARBITRATION: SYNC > COMPLETION > REQUEST
  // ===========================================================================

  // Priority 1 (Highest): Eligible Sync blocks Completion and Request selection
  property p_prio_sync_highest;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    sync_eligible |=> (!completion_rd_en && !request_rd_en);
  endproperty
  a_prio_sync_highest: assert property (p_prio_sync_highest)
    else $error("[SVA][ARBITRATION] Lower-priority source selected while Sync FIFO was eligible.");
  cover property (p_prio_sync_highest);

  // Priority 2 (Middle): When Sync is ineligible, non-empty Completion blocks Request
  property p_prio_comp_over_req;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!sync_eligible && comp_eligible) |=> (!sync_rd_en && !request_rd_en);
  endproperty
  a_prio_comp_over_req: assert property (p_prio_comp_over_req)
    else $error("[SVA][ARBITRATION] Invalid source selected when Completion had highest eligibility.");
  cover property (p_prio_comp_over_req);

  // Priority 3 (Lowest): Request only when Sync and Completion are both ineligible
  property p_prio_req_lowest;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!sync_eligible && !comp_eligible && req_eligible) |=> (!sync_rd_en && !completion_rd_en);
  endproperty
  a_prio_req_lowest: assert property (p_prio_req_lowest)
    else $error("[SVA][ARBITRATION] Invalid source selected when only Request was eligible.");
  cover property (p_prio_req_lowest);

  // Idle when no source is eligible
  property p_idle_when_none_eligible;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!any_src_eligible) |=> !any_rd_en;
  endproperty
  a_idle_when_none_eligible: assert property (p_idle_when_none_eligible)
    else $error("[SVA][ARBITRATION] *_rd_en asserted when no queue was eligible.");
  cover property (p_idle_when_none_eligible);

  // Forward progress from idle: when idle and any source is eligible, winning *_rd_en must assert
  property p_arb_forward_progress_from_idle;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (past_valid && !any_rd_en && !clk_hs_start && !pl_cfg_vld &&
     !$past(any_rd_en) && !$past(clk_hs_start) && any_src_eligible)
    |=> any_rd_en;
  endproperty
  a_arb_forward_progress_from_idle: assert property (p_arb_forward_progress_from_idle)
    else $error("[SVA][ARBITRATION] Eligible source not serviced from idle arbitration boundary.");
  cover property (p_arb_forward_progress_from_idle);

  // ===========================================================================
  // 4. CREDIT GATING & CREDIT_DECR CONTRACT
  // ===========================================================================

  // Sync and Request reads are strictly blocked when avail_credit == 0
  property p_no_sync_req_rd_without_credit;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!avail_credit) |=> (!sync_rd_en && !request_rd_en);
  endproperty
  a_no_sync_req_rd_without_credit: assert property (p_no_sync_req_rd_without_credit)
    else $error("[SVA][CREDIT] sync_rd_en or request_rd_en asserted when avail_credit == 0.");
  cover property (p_no_sync_req_rd_without_credit);

  // credit_decr must be 0 whenever pl_cfg_vld is 0
  property p_credit_decr_zero_when_invalid;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!pl_cfg_vld) |-> (credit_decr === 1'b0);
  endproperty
  a_credit_decr_zero_when_invalid: assert property (p_credit_decr_zero_when_invalid)
    else $error("[SVA][CREDIT] credit_decr asserted while pl_cfg_vld == 0.");
  cover property (p_credit_decr_zero_when_invalid);

  // credit_decr is a 1-cycle pulse aligned with Chunk 1 only
  property p_credit_decr_single_cycle;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (credit_decr === 1'b1) |=> (credit_decr === 1'b0);
  endproperty
  a_credit_decr_single_cycle: assert property (p_credit_decr_single_cycle)
    else $error("[SVA][CREDIT] credit_decr remained high for more than 1 clock cycle.");
  cover property (p_credit_decr_single_cycle);

  // ===========================================================================
  // 5. CLOCK-GATING EXIT & RDI HANDSHAKE PROTOCOL
  // ===========================================================================

  // Active state suppresses or clears clk_hs_start
  property p_no_clk_hs_when_active;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    active_flag |=> !clk_hs_start;
  endproperty
  a_no_clk_hs_when_active: assert property (p_no_clk_hs_when_active)
    else $error("[SVA][CLK_HS] clk_hs_start asserted or remained high after active_flag == 1.");
  cover property (p_no_clk_hs_when_active);

  // No spurious clk_hs_start wakeup when no read is pending
  property p_no_spurious_clk_hs_when_idle;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!clk_hs_start && !any_rd_en && past_valid && !$past(any_rd_en)) |=> !clk_hs_start;
  endproperty
  a_no_spurious_clk_hs_when_idle: assert property (p_no_spurious_clk_hs_when_idle)
    else $error("[SVA][CLK_HS] Spurious clk_hs_start asserted with no pending read.");
  cover property (p_no_spurious_clk_hs_when_idle);

  // Gated read initiates clk_hs_start, deasserts *_rd_en, and starts no new valid output
  property p_clk_hs_assert_on_gated_read;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (any_rd_en && !active_flag && !lp_clk_ack)
    |=> (clk_hs_start && !any_rd_en && !$rose(pl_cfg_vld));
  endproperty
  a_clk_hs_assert_on_gated_read: assert property (p_clk_hs_assert_on_gated_read)
    else $error("[SVA][CLK_HS] Failed to assert clk_hs_start or withhold new pl_cfg_vld on gated read.");
  cover property (p_clk_hs_assert_on_gated_read);

  // While gated without acknowledgement, clk_hs_start holds high and pl_cfg_vld / *_rd_en stay 0
  property p_clk_hs_hold_until_ready;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (clk_hs_start && !active_flag && !lp_clk_ack)
    |=> (clk_hs_start && !any_rd_en && !pl_cfg_vld);
  endproperty
  a_clk_hs_hold_until_ready: assert property (p_clk_hs_hold_until_ready)
    else $error("[SVA][CLK_HS] Handshake dropped early or leaked pl_cfg_vld / *_rd_en while stalled.");
  cover property (p_clk_hs_hold_until_ready);

  // once lp_clk_ack or active_flag is sampled, clk_hs_start clears (may cause error)
  property p_clk_hs_exit_and_delivery;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (clk_hs_start && (lp_clk_ack || active_flag))
    |=> (!clk_hs_start && !pl_cfg_vld)
    ##1 pl_cfg_vld
    ##1 pl_cfg_vld;
  endproperty
  a_clk_hs_exit_and_delivery: assert property (p_clk_hs_exit_and_delivery)
    else $error("[SVA][CLK_HS] Handshake exit failed to clear clk_hs_start and deliver 2-chunk packet.");
  cover property (p_clk_hs_exit_and_delivery);

  // ===========================================================================
  // 6. OUTPUT FRAMING & END-TO-END 64B
  // ===========================================================================

  // Output bus pl_cfg must be 0 whenever pl_cfg_vld == 0
  property p_pl_cfg_zero_when_idle;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (!pl_cfg_vld) |-> (pl_cfg === '0);
  endproperty
  a_pl_cfg_zero_when_idle: assert property (p_pl_cfg_zero_when_idle)
    else $error("[SVA][OUTPUT] pl_cfg is non-zero while pl_cfg_vld == 0.");
  cover property (p_pl_cfg_zero_when_idle);

  // Every started packet must complete Chunk 2
  property p_two_chunk_framing_and_chunk2_no_crd;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (sva_stream_synced && sva_chunk2_pending) |-> (pl_cfg_vld && (credit_decr === 1'b0));
  endproperty
  a_two_chunk_framing_and_chunk2_no_crd: assert property (p_two_chunk_framing_and_chunk2_no_crd)
    else $error("[SVA][FRAMING] Missing Chunk 2 on pl_cfg_vld or non-zero credit_decr on Chunk 2.");
  cover property (p_two_chunk_framing_and_chunk2_no_crd);

  // Active-mode Sync packet: [31:0] + credit_decr=bit[64] in T2, [63:32] + credit_decr=0 in T3
  property p_sync_active_data_and_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    logic                  v_crd_flag;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (sync_rd_en && active_flag)
    ##1 (active_flag && !$isunknown(sync_fifo_data),
         v_payload  = sync_fifo_data[DATA_WIDTH-1:0],
         v_crd_flag = sync_fifo_data[DATA_WIDTH])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === v_crd_flag))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_sync_active_data_and_crd: assert property (p_sync_active_data_and_crd)
    else $error("[SVA][DATA_SYNC] Active Sync packet mismatch on pl_cfg chunks or credit_decr.");
  cover property (p_sync_active_data_and_crd);

  // Active-mode Completion packet: [31:0] then [63:32], credit_decr always 0 regardless of bit[64]
  property p_comp_active_data_and_no_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (completion_rd_en && active_flag)
    ##1 (active_flag && !$isunknown(completion_pkt_data),
         v_payload = completion_pkt_data[DATA_WIDTH-1:0])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === 1'b0))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_comp_active_data_and_no_crd: assert property (p_comp_active_data_and_no_crd)
    else $error("[SVA][DATA_COMP] Active Completion packet mismatch on pl_cfg chunks or non-zero credit_decr.");
  cover property (p_comp_active_data_and_no_crd);

  // Active-mode Request packet: [31:0] + credit_decr=bit[64] in T2, [63:32] + credit_decr=0 in T3
  property p_req_active_data_and_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    logic                  v_crd_flag;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (request_rd_en && active_flag)
    ##1 (active_flag && !$isunknown(request_pkt_data),
         v_payload  = request_pkt_data[DATA_WIDTH-1:0],
         v_crd_flag = request_pkt_data[DATA_WIDTH])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === v_crd_flag))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_req_active_data_and_crd: assert property (p_req_active_data_and_crd)
    else $error("[SVA][DATA_REQ] Active Request packet mismatch on pl_cfg chunks or credit_decr.");
  cover property (p_req_active_data_and_crd);

  // Handshake-mode Sync packet delivery after clock-gating exit
  property p_sync_hs_data_and_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    logic                  v_crd_flag;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (sync_rd_en && !active_flag && !lp_clk_ack)
    ##1 (clk_hs_start && !active_flag && !lp_clk_ack)[*0:$]
    ##1 (clk_hs_start && (lp_clk_ack || active_flag))
    ##1 (!clk_hs_start && !$isunknown(sync_fifo_data),
         v_payload  = sync_fifo_data[DATA_WIDTH-1:0],
         v_crd_flag = sync_fifo_data[DATA_WIDTH])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === v_crd_flag))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_sync_hs_data_and_crd: assert property (p_sync_hs_data_and_crd)
    else $error("[SVA][DATA_SYNC_HS] Handshake Sync packet mismatch on pl_cfg chunks or credit_decr.");
  cover property (p_sync_hs_data_and_crd);

  // Handshake-mode Completion packet delivery after clock-gating exit (credit_decr == 0)
  property p_comp_hs_data_and_no_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (completion_rd_en && !active_flag && !lp_clk_ack)
    ##1 (clk_hs_start && !active_flag && !lp_clk_ack)[*0:$]
    ##1 (clk_hs_start && (lp_clk_ack || active_flag))
    ##1 (!clk_hs_start && !$isunknown(completion_pkt_data),
         v_payload = completion_pkt_data[DATA_WIDTH-1:0])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === 1'b0))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_comp_hs_data_and_no_crd: assert property (p_comp_hs_data_and_no_crd)
    else $error("[SVA][DATA_COMP_HS] Handshake Completion packet mismatch on pl_cfg chunks or credit_decr.");
  cover property (p_comp_hs_data_and_no_crd);

  // Handshake-mode Request packet delivery after clock-gating exit
  property p_req_hs_data_and_crd;
    logic [DATA_WIDTH-1:0] v_payload;
    logic                  v_crd_flag;
    @(posedge lclk) disable iff (!sys_rst || ctrl_is_unknown)
    (request_rd_en && !active_flag && !lp_clk_ack)
    ##1 (clk_hs_start && !active_flag && !lp_clk_ack)[*0:$]
    ##1 (clk_hs_start && (lp_clk_ack || active_flag))
    ##1 (!clk_hs_start && !$isunknown(request_pkt_data),
         v_payload  = request_pkt_data[DATA_WIDTH-1:0],
         v_crd_flag = request_pkt_data[DATA_WIDTH])
    |=> (pl_cfg_vld && (pl_cfg === v_payload[CHUNK_WIDTH-1:0]) && (credit_decr === v_crd_flag))
    ##1 (pl_cfg_vld && (pl_cfg === v_payload[DATA_WIDTH-1:CHUNK_WIDTH]) && (credit_decr === 1'b0));
  endproperty
  a_req_hs_data_and_crd: assert property (p_req_hs_data_and_crd)
    else $error("[SVA][DATA_REQ_HS] Handshake Request packet mismatch on pl_cfg chunks or credit_decr.");
  cover property (p_req_hs_data_and_crd);

endmodule
