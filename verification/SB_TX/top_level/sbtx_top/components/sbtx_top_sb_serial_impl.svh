`ifndef SBTX_TOP_SB_SERIAL_IMPL_SVH
`define SBTX_TOP_SB_SERIAL_IMPL_SVH

// =============================================================================
// TRACK A IMPLEMENTATION: SBCLK Serial Bus, SBINIT Bring-up & Lifecycle
// =============================================================================
// Owner: Track A (Flows 1, 2, 3-Serial-Match, 6)
// Loops: ctrl_seqr_loop, sbrx_seqr_loop, phy_input_loop,
//        sbrx_mon_loop, sb_serial_mon_loop
// Helpers: try_match_sb, flush_on_reset, is_drained, wait_for_drain,
//          check_queue_empty, check_phase, report_phase
// =============================================================================

// -----------------------------------------------------------------------------
// [Step A1 - DONE] Control Sequencer Predictor (LCLK)
// Tracks RST_n, cur_state, cur_send_pattern, cur_progress_stop
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::ctrl_seqr_loop();
  sbtx_top_ctrl_sequence_item item;
  LTSM_state_e next_state;

  forever begin
    sb_ctrl_seqr_fifo.get(item);

    // 0. Skip unknown RST_n values (e.g. X at t=0)
    if ($isunknown(item.RST_n))
      continue;

    // 1. Reset handling
    if (item.RST_n == 1'b0) begin
      flush_on_reset();
      continue;
    end

    // 2. Immune against leaving SBINIT and returning later (FSM clears pattern regs)
    next_state = LTSM_state_e'(item.State);
    if (cur_state == SBINIT && next_state != SBINIT) begin
      pat_detected_seen     = 1'b0;
      pat_done_seen         = 1'b0;
      pat_words_after_det   = 0;
      out_of_rst_words_seen = 0;
    end

    // 3. Latch shadow control state
    cur_state         = next_state;
    cur_send_pattern  = item.Send_Pattern;
    cur_progress_stop = item.Progress_Stop;
  end
endtask

// -----------------------------------------------------------------------------
// [Step A2] SBRX SBINIT Sequencer Predictor (SBCLK)
// TODO:
//   - Ignore X on SB_RST_n; if SB_RST_n == 0, clear SBINIT flags (pat_detected_seen, etc.)
//   - When cur_state == SBINIT && item.Pattern_Detected == 1'b1 && !pat_detected_seen:
//       set pat_detected_seen = 1'b1
//       increment exp_pat_done_cnt and exp_pat_synch_cnt
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_seqr_loop();
  sbtx_top_sbrx_sbinit_sequence_item item;
  forever begin
    sb_sbrx_sbinit_seqr_fifo.get(item);
    // TODO [Step A2]
  end
endtask

// -----------------------------------------------------------------------------
// [Step A2] SBRX SBINIT Monitor Checker (SBCLK)
// TODO:
//   - On rising edge / pulse of item.Pattern_Done:
//       increment act_pat_done_cnt, set pat_done_seen = 1'b1
//       verify act_pat_done_cnt <= exp_pat_done_cnt (else `uvm_error + error_count++)
//       verify pat_words_after_det >= 4 if applicable
//       -> drain_ev
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_mon_loop();
  sbtx_top_sbrx_sbinit_sequence_item item;
  forever begin
    sb_sbrx_mon_fifo.get(item);
    // TODO [Step A2]
  end
endtask

// -----------------------------------------------------------------------------
// [Step A3] SB Serial Bus Monitor Checker (SBCLK)
// TODO [Layer 1]:
//   - If cur_state == RESET: any deserialized word is an error (`uvm_error)
//   - If cur_state == SBINIT && !pat_done_seen:
//       expect SBINIT_PATTERN_WORD (64'h5555_5555_5555_5555)
//       if pat_detected_seen, increment pat_words_after_det
//   - If cur_state == SBINIT && pat_done_seen:
//       handle SBINIT_OUT_OF_RST_WORD (64'h0600_0100_0024_4012) or route to act_sb_q
// TODO [Layer 2]:
//   - Outside SBINIT pattern phase, push item.data into act_sb_q and call try_match_sb()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sb_serial_mon_loop();
  sbtx_top_sb_serial_sequence_item item;
  forever begin
    sb_sb_serial_mon_fifo.get(item);
    // TODO [Step A3 / A4]
  end
endtask

// -----------------------------------------------------------------------------
// [Step A4] PHY Message Predictor (LCLK)
// TODO:
//   - When item.en == 1'b1 (and cur_state != RESET):
//       build sb_pkt_t with src_tag = PHY_PKT, emit_time = $realtime
//       handle 1-word (data_marker == 0) vs 2-word (data_marker == 1) packets
//       push completed packet onto exp_phy_q and call try_match_sb()
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::phy_input_loop();
  pe_sbtx_PHY_sequence_item item;
  forever begin
    sb_pe_phy_seqr_fifo.get(item);
    // TODO [Step A4]
  end
endtask

// -----------------------------------------------------------------------------
// [Step A5] Multi-Head Out-of-Order Matcher on SBTX_DATA
// TODO:
//   - While act_sb_q.size() > 0:
//       1. If sb_128b_locked == 1 (Layer 4): MUST match word[1] of sb_locked_src head!
//       2. Else compare act_sb_q[0] against heads of:
//            exp_phy_q, exp_d2d_req_q, exp_d2d_rar_q, exp_d2d_compl_q
//       3. On match: pop act_sb_q[0]; if 2-word packet, lock sb_128b_locked for word[1];
//          else pop head packet, pass_count++, -> drain_ev
//       4. On mismatch (when expected queues are non-empty or unexpected word):
//          log `uvm_error, error_count++, pop act_sb_q[0]
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_sb();
  // TODO [Step A5]
endfunction

// -----------------------------------------------------------------------------
// [Step A1 - DONE] Reset Flush (Shared by Track A & Track B)
// Clears all shadow state, expected/actual queues, and pending counters
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::flush_on_reset();
  // Control & SBINIT shadow state
  cur_state             = RESET;
  cur_send_pattern      = 1'b0;
  cur_progress_stop     = 1'b0;
  pat_detected_seen     = 1'b0;
  pat_done_seen         = 1'b0;
  pat_words_after_det   = 0;
  out_of_rst_words_seen = 0;
  sb_128b_locked        = 1'b0;
  sb_locked_src         = PHY_PKT;

  // Serial bus queues (Track A + Track B Remote D2D)
  exp_phy_q.delete();
  exp_d2d_req_q.delete();
  exp_d2d_rar_q.delete();
  exp_d2d_compl_q.delete();
  act_sb_q.delete();

  // Completion & UIRB queues (Track B)
  exp_comp_q.delete();
  act_comp_q.delete();
  exp_uirb_req_q.delete();
  act_uirb_req_q.delete();
  pending_rar_q.delete();

  // Counters
  exp_pat_done_cnt  = 0;
  act_pat_done_cnt  = 0;
  exp_pat_synch_cnt = 0;
  act_pat_synch_cnt = 0;
  exp_rdi_crd_cnt   = 0;
  act_rdi_crd_cnt   = 0;
  exp_uie_cnt       = 0;
  act_uie_cnt       = 0;

  -> drain_ev;
endfunction

// -----------------------------------------------------------------------------
// [Step A3] Drain Predicate & Waiter
// -----------------------------------------------------------------------------
function bit sbtx_top_scoreboard::is_drained();
  return (exp_phy_q.size()       == 0) &&
         (exp_d2d_req_q.size()   == 0) &&
         (exp_d2d_rar_q.size()   == 0) &&
         (exp_d2d_compl_q.size() == 0) &&
         (act_sb_q.size()        == 0) &&
         (exp_comp_q.size()      == 0) &&
         (act_comp_q.size()      == 0) &&
         (exp_uirb_req_q.size()  == 0) &&
         (act_uirb_req_q.size()  == 0) &&
         (pending_rar_q.size()   == 0) &&
         (exp_pat_done_cnt       == act_pat_done_cnt)  &&
         (exp_pat_synch_cnt      == act_pat_synch_cnt) &&
         (exp_rdi_crd_cnt        == act_rdi_crd_cnt)   &&
         (exp_uie_cnt            == act_uie_cnt);
endfunction

task sbtx_top_scoreboard::wait_for_drain(time timeout_ns = 100us);
  if (is_drained()) return;
  fork
    begin : wait_done
      while (!is_drained()) @(drain_ev);
    end
    begin : wait_timeout
      #(timeout_ns);
      `uvm_warning("SBTX_SB", $sformatf("wait_for_drain() timed out after %0t", timeout_ns))
    end
  join_any
  disable fork;
endtask

function void sbtx_top_scoreboard::check_queue_empty(string q_name, int q_size);
  if (q_size != 0) begin
    error_count++;
    `uvm_error("SBTX_SB", $sformatf("End-of-test leftover items in %s: %0d", q_name, q_size))
  end
endfunction

// -----------------------------------------------------------------------------
// [Step A3] End-of-Test Audit & Summary Report
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::check_phase(uvm_phase phase);
  super.check_phase(phase);

  check_queue_empty("exp_phy_q",       exp_phy_q.size());
  check_queue_empty("exp_d2d_req_q",   exp_d2d_req_q.size());
  check_queue_empty("exp_d2d_rar_q",   exp_d2d_rar_q.size());
  check_queue_empty("exp_d2d_compl_q", exp_d2d_compl_q.size());
  check_queue_empty("act_sb_q",        act_sb_q.size());
  check_queue_empty("exp_comp_q",      exp_comp_q.size());
  check_queue_empty("act_comp_q",      act_comp_q.size());
  check_queue_empty("exp_uirb_req_q",  exp_uirb_req_q.size());
  check_queue_empty("act_uirb_req_q",  act_uirb_req_q.size());
  check_queue_empty("pending_rar_q",   pending_rar_q.size());

  if (exp_pat_done_cnt != act_pat_done_cnt) begin
    error_count++;
    `uvm_error("SBTX_SB", $sformatf("Pattern_Done mismatch: exp=%0d act=%0d", exp_pat_done_cnt, act_pat_done_cnt))
  end
  if (exp_pat_synch_cnt != act_pat_synch_cnt) begin
    error_count++;
    `uvm_error("SBTX_SB", $sformatf("Pattern_Done_Synch mismatch: exp=%0d act=%0d", exp_pat_synch_cnt, act_pat_synch_cnt))
  end
  if (exp_rdi_crd_cnt != act_rdi_crd_cnt) begin
    error_count++;
    `uvm_error("SBTX_SB", $sformatf("pl_cfg_crd mismatch: exp=%0d act=%0d", exp_rdi_crd_cnt, act_rdi_crd_cnt))
  end
  if (exp_uie_cnt != act_uie_cnt) begin
    error_count++;
    `uvm_error("SBTX_SB", $sformatf("UIE mismatch: exp=%0d act=%0d", exp_uie_cnt, act_uie_cnt))
  end
endfunction

function void sbtx_top_scoreboard::report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info("SBTX_SB", $sformatf(
    {"\n================= SBTX_TOP SCOREBOARD SUMMARY =================\n",
     "  PASS  : %0d\n",
     "  ERROR : %0d\n",
     "  Pattern_Done       : exp=%0d act=%0d\n",
     "  Pattern_Done_Synch : exp=%0d act=%0d\n",
     "  pl_cfg_crd         : exp=%0d act=%0d\n",
     "  UIE                : exp=%0d act=%0d\n",
     "  Ser_Done pulses    : %0d\n",
     "==============================================================="},
    pass_count, error_count,
    exp_pat_done_cnt,  act_pat_done_cnt,
    exp_pat_synch_cnt, act_pat_synch_cnt,
    exp_rdi_crd_cnt,   act_rdi_crd_cnt,
    exp_uie_cnt,       act_uie_cnt,
    ser_done_cnt
  ), UVM_LOW)
endfunction

`endif // SBTX_TOP_SB_SERIAL_IMPL_SVH
