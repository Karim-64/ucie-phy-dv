`ifndef SBTX_TOP_SB_LCLK_IMPL_SVH
`define SBTX_TOP_SB_LCLK_IMPL_SVH

// =============================================================================
// TRACK B IMPLEMENTATION: LCLK D2D Decode, UIRB, Completions & Control Monitor
// =============================================================================
// Owner: Track B (Flows 3-Decode, 4, 5)
// Loops: d2d_input_loop, uirb_mon_loop, uirb_seqr_loop,
//        sbrx_comp_mon_loop, ctrl_mon_loop
// Helpers: try_match_comp, try_match_uirb, format_ur_comp
// =============================================================================

// -----------------------------------------------------------------------------
// [Step B1] Control Monitor Checker (LCLK)
// Monitors: Pattern_Done_Synch, pl_cfg_crd, UIE, Ser_Done, PHY_Resend_Req
// TODO:
//   - Track rising edges / pulses on item.Pattern_Done_Synch -> act_pat_synch_cnt++
//   - Track pulses on item.pl_cfg_crd                        -> act_rdi_crd_cnt++
//   - Track pulses on item.UIE                               -> act_uie_cnt++
//   - Track pulses on item.Ser_Done                          -> ser_done_cnt++
//   - Trigger -> drain_ev whenever a counter advances
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::ctrl_mon_loop();
  sbtx_top_ctrl_sequence_item item;
  forever begin
    sb_ctrl_mon_fifo.get(item);
    // TODO [Step B1]
  end
endtask

// -----------------------------------------------------------------------------
// [Step B2] SBRX Completion Monitor Loop (LCLK)
// Monitors: Comp_Vld, Completion_Message[63:0] (from sbtx_top_sbrx_comp_agent)
// TODO:
//   - When item.Comp_Vld === 1'b1:
//       push item.Completion_Message onto act_comp_q
//       call try_match_comp()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_comp_mon_loop();
  sbtx_top_sbrx_comp_sequence_item item;
  forever begin
    sb_sbrx_comp_mon_fifo.get(item);
    // TODO [Step B2]
  end
endtask

// -----------------------------------------------------------------------------
// [Step B2] In-Order Completion Matcher (exp_comp_q vs act_comp_q)
// TODO:
//   - While exp_comp_q.size() > 0 && act_comp_q.size() > 0:
//       pop both heads, compare 64b words
//       on match: pass_count++, -> drain_ev
//       on mismatch: error_count++, `uvm_error with exp vs act hex
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_comp();
  // TODO [Step B2]
endfunction

// -----------------------------------------------------------------------------
// [Step B3] D2D Packet Classifier & Predictor (LCLK)
// Reads assembled packets from wr_control_sbtx_agent (sb_wr_control_pkt_fifo)
// TODO:
//   1. If item.UIE == 1'b1 (illegal opcode / parity error):
//        exp_uie_cnt++ and continue (no FIFO_WR, no SBTX_DATA)
//   2. If item.FIFO_WR == 1'b0: continue
//   3. Classify packet using markers + cur_state (mirroring Decoder_SBTX.sv):
//      a) Non-ACTIVE (cur_state != ACTIVE):
//         - If !item.Comp_Marker: exp_rdi_crd_cnt++
//         - If Remote RAR: push format_ur_comp(hdr) + echoed data word to exp_comp_q
//           and call try_match_comp()
//      b) ACTIVE — Remote D2D (Req / Compl / Remote RAR):
//         - Assemble 1-word or 2-word sb_pkt_t
//         - Push into exp_d2d_req_q / exp_d2d_compl_q / exp_d2d_rar_q
//         - Increment exp_rdi_crd_cnt (for non-completion)
//         - Call try_match_sb()   <-- Handoff to Track A matcher
//      c) ACTIVE — Local UIRB RAR:
//         - Build uirb_req_t, push to exp_uirb_req_q and pending_rar_q
//         - Call try_match_uirb()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::d2d_input_loop();
  wr_control_sbtx_sequence_item item;
  forever begin
    sb_wr_control_pkt_fifo.get(item);
    // TODO [Step B3]
  end
endtask

// -----------------------------------------------------------------------------
// [Step B3] Unsupported Request (UR) Completion Formatter
// Replicates Decoder_SBTX.sv Format_Comp(..., Completion_With_64b_Data, 1'b1)
// TODO:
//   - Swap srcid/dstid, set UR status, opcode = Completion_With_64b_Data,
//     preserve tag, recompute cp/dp parity bits per Decoder_SBTX.sv
// -----------------------------------------------------------------------------
function logic [DATA_WIDTH-1:0] sbtx_top_scoreboard::format_ur_comp(logic [DATA_WIDTH-1:0] req_hdr);
  // TODO [Step B3]
  return '0;
endfunction

// -----------------------------------------------------------------------------
// [Step B4] UIRB Output Monitor Loop (LCLK)
// Monitors: UIRB_RD_EN, UIRB_WR_EN, UIRB_Addr[23:0], UIRB_BE[7:0], UIRB_Data[63:0]
// TODO:
//   - When item.uirb_rd_en === 1'b1 || item.uirb_wr_en === 1'b1:
//       pack uirb_req_t and push onto act_uirb_req_q
//       call try_match_uirb()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::uirb_mon_loop();
  Decoder_SBTX_uirb_sequence_item item;
  forever begin
    sb_uirb_mon_fifo.get(item);
    // TODO [Step B4]
  end
endtask

// -----------------------------------------------------------------------------
// [Step B4] Reactive UIRB Sequencer Predictor (LCLK)
// Monitors driven UIRB_Done + UIRB_Resp[63:0]
// TODO:
//   - When item.uirb_done === 1'b1:
//       pop oldest entry from pending_rar_q
//       build SC completion header (and 64b item.uirb_resp beat for reads)
//       push completion word(s) onto exp_comp_q, exp_rdi_crd_cnt++
//       call try_match_comp()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::uirb_seqr_loop();
  Decoder_SBTX_uirb_sequence_item item;
  forever begin
    sb_dec_uirb_seqr_fifo.get(item);
    // TODO [Step B4]
  end
endtask

// -----------------------------------------------------------------------------
// [Step B4] In-Order UIRB Request Matcher (exp_uirb_req_q vs act_uirb_req_q)
// TODO:
//   - While exp_uirb_req_q.size() > 0 && act_uirb_req_q.size() > 0:
//       pop both heads, compare is_rd, is_wr, addr, be (and data for writes)
//       on match: pass_count++, -> drain_ev
//       on mismatch: error_count++, `uvm_error with exp vs act fields
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_uirb();
  // TODO [Step B4]
endfunction

`endif // SBTX_TOP_SB_LCLK_IMPL_SVH
