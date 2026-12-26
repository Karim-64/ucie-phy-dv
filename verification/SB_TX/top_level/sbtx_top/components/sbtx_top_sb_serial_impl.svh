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
// ctrl_seqr_loop: tracks RST_n, LTSM state, Send_Pattern, and Progress_Stop.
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
      in_reset = 1'b1;
      flush_on_reset();
      continue;
    end
    in_reset = 1'b0;

    // 2. Immune against leaving SBINIT and returning later (FSM clears pattern regs)
    next_state = LTSM_state_e'(item.State);
    if (cur_state == SBINIT && next_state != SBINIT) begin
      allow_inflight_oor    = pat_done_seen;
      pat_detected_seen     = 1'b0;
      pat_done_seen         = 1'b0;
      pat_words_after_det   = 0;
      out_of_rst_words_seen = 0;
    end
    if (cur_state != RESET && next_state == RESET) begin
      reset_enter_time = $realtime;
    end

    // 3. Latch shadow control state
    cur_state         = next_state;
    cur_send_pattern  = item.Send_Pattern;
    cur_progress_stop = item.Progress_Stop;
  end
endtask

// -----------------------------------------------------------------------------
// sbrx_seqr_loop: tracks SB_RST_n and arms expected Pattern_Done/Synch counts.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_seqr_loop();
  sbtx_top_sbrx_sbinit_sequence_item item;
  forever begin
    sb_sbrx_sbinit_seqr_fifo.get(item);

    // 0. Skip unknown RST_n values (e.g. X at t=0)
    if ($isunknown(item.SB_RST_n))
      continue;

    // 1. Reset handling (SB_RST_n can assert independently of RST_n)
    if (item.SB_RST_n == 1'b0) begin
      pat_detected_seen     = 1'b0;
      pat_done_seen         = 1'b0;
      pat_words_after_det   = 0;
      out_of_rst_words_seen = 0;
      allow_inflight_oor    = 1'b0;
      continue;
    end

    if(cur_state == SBINIT && item.Pattern_Detected == 1'b1 && pat_detected_seen == 1'b0) begin
      pat_detected_seen = 1'b1;
      exp_pat_done_cnt++;
      exp_pat_done_synch_cnt++;
    end
  end
endtask

// -----------------------------------------------------------------------------
// sbrx_mon_loop: counts observed SBCLK Pattern_Done pulses and checks bounds.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_mon_loop();
  sbtx_top_sbrx_sbinit_sequence_item item;
  forever begin
    sb_sbrx_mon_fifo.get(item);

    if(item.Pattern_Done == 1'b1) begin
      pat_done_seen = 1'b1;
      act_pat_done_cnt++;

      // exp_pat_done_cnt will always be >= act_pat_done_cnt,
      // but we check for the case where the DUT produces more Pattern_Done than expected
      if(act_pat_done_cnt > exp_pat_done_cnt) begin
        `uvm_error("SBTX_TOP_Scoreboard", $sformatf("Unexpected Pattern_Done seen in SBRX monitor. Expected %0d, got %0d",
          exp_pat_done_cnt, act_pat_done_cnt));
          error_count++;
      end
      else pass_count++;
      -> drain_ev;
    end
  end
endtask

// -----------------------------------------------------------------------------
// sb_serial_mon_loop: validates SBINIT pattern/OOR words and routes frames to act_sb_q.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sb_serial_mon_loop();
  sbtx_top_sb_serial_sequence_item item;
  bit has_exp_pkt;
  forever begin
    sb_sb_serial_mon_fifo.get(item);

    // 1. SBINIT pattern bring-up period (before Pattern_Done)
    if (cur_state == SBINIT && pat_done_seen == 1'b0) begin
      if (item.data !== SBINIT_PATTERN_WORD) begin
        `uvm_error("SBTX_TOP_Scoreboard", $sformatf("during pattern generation period, the pattern wasn't correctly sent @%0t (got 0x%016h)", $time, item.data));
        error_count++;
      end
      else pass_count++;

      // counting the 4 post pattern generation after pattern_detected
      if (pat_detected_seen)
        pat_words_after_det++;
    end
    // 2. Out-of-Reset message (in SBINIT after Pattern_Done, or finishing in flight right after leaving SBINIT)
    else if (act_sb_q.size() == 0 && item.data === SBINIT_OUT_OF_RST_WORD &&
             ((cur_state == SBINIT && pat_done_seen) || allow_inflight_oor)) begin
      pass_count++;
      out_of_rst_words_seen++;
      if (cur_state != SBINIT)
        allow_inflight_oor = 1'b0;
    end
    // 3. RESET state: allow an already in-flight frame to finish within 1 frame window (~700ns)
    else if (cur_state == RESET) begin
      has_exp_pkt = (exp_phy_q.size() > 0 || exp_d2d_req_q.size() > 0 ||
                     exp_d2d_rar_q.size() > 0 || exp_d2d_compl_q.size() > 0);
      if ((($realtime - reset_enter_time) > 700ns) || !has_exp_pkt) begin
        `uvm_error("SBTX_TOP_Scoreboard", $sformatf("Data was being serialized during reset state @%0t (data=0x%016h)", $time, item.data));
        error_count++;
      end
      else begin
        act_sb_q.push_back(item.data);
        try_match_sb();
      end
    end
    // 4. Normal serialized message traffic
    else begin
      if (cur_state != SBINIT)
        allow_inflight_oor = 1'b0;
      act_sb_q.push_back(item.data);
      try_match_sb();
    end
  end
endtask

// -----------------------------------------------------------------------------
// phy_input_loop: packs accepted PHY beats (1- or 2-word) into exp_phy_q.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::phy_input_loop();
  pe_sbtx_PHY_sequence_item item;
  sb_pkt_t phy_pkt;
  forever begin
    sb_pe_phy_seqr_fifo.get(item);

    // Gate strictly on ctrl_seqr_loop's in_reset flag (ctrl_agt is sole RST_n driver).
    // Do NOT drop PHY requests when State == RESET: Priority_Encoder_SBTX has no State
    // input, so accepted PHY beats enter Async_FIFO_SBTX and serialize after leaving RESET.
    if (in_reset)
      continue;

    phy_pkt.emit_time = $realtime();
    phy_pkt.src_tag   = PHY_PKT;
    phy_pkt.header    = item.data;
    phy_pkt.has_data  = 1'b0;
    if (item.data_marker == 1'b1) begin
      phy_pkt.has_data = 1'b1;
      sb_pe_phy_seqr_fifo.get(item);
      if (in_reset)
        continue;
      phy_pkt.data = item.data;
    end
    exp_phy_q.push_back(phy_pkt);
    try_match_sb();
  end
endtask

// -----------------------------------------------------------------------------
// try_match_sb: multi-head out-of-order matcher for SBTX_DATA across all 4 sources.
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_sb();
  logic [DATA_WIDTH-1:0] act_hdr;
  logic [DATA_WIDTH-1:0] act_data;
  sb_pkt_t               exp_pkt;
  packet_type_e          matched_src;
  bit                    found;
  bit                    found_exact_128;
  bit                    found_64;
  bit                    need_second_word;
  bit                    m_phy, m_req, m_rar, m_compl;

  while (act_sb_q.size() > 0) begin
    act_hdr          = act_sb_q[0];
    found            = 1'b0;
    found_exact_128  = 1'b0;
    found_64         = 1'b0;
    need_second_word = 1'b0;

    m_phy   = (exp_phy_q.size() > 0       && exp_phy_q[0].header === act_hdr);
    m_req   = (exp_d2d_req_q.size() > 0   && exp_d2d_req_q[0].header === act_hdr);
    m_rar   = (exp_d2d_rar_q.size() > 0   && exp_d2d_rar_q[0].header === act_hdr);
    m_compl = (exp_d2d_compl_q.size() > 0 && exp_d2d_compl_q[0].header === act_hdr);

    // 1. If no expected queue head matches this header -> unexpected serial word
    if (!(m_phy || m_req || m_rar || m_compl)) begin
      error_count++;
      `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
        "Unexpected SBTX_DATA header 0x%016h (exp sizes: phy=%0d req=%0d rar=%0d compl=%0d)",
        act_hdr, exp_phy_q.size(), exp_d2d_req_q.size(), exp_d2d_rar_q.size(), exp_d2d_compl_q.size()))
      void'(act_sb_q.pop_front());
      continue;
    end

    // 2. If any matching candidate expects a 2nd word (128b), wait until word 1 arrives
    //    so we can disambiguate identical headers across queues using (header, data).
    need_second_word = (m_phy   && exp_phy_q[0].has_data)     ||
                       (m_req   && exp_d2d_req_q[0].has_data) ||
                       (m_rar   && exp_d2d_rar_q[0].has_data) ||
                       (m_compl && exp_d2d_compl_q[0].has_data);
    if (need_second_word && act_sb_q.size() < 2)
      return;

    // 3a. Prefer an exact 128b (header, data) match across all 4 queue heads
    if (act_sb_q.size() >= 2) begin
      act_data = act_sb_q[1];
      if (m_phy && exp_phy_q[0].has_data && exp_phy_q[0].data === act_data) begin
        found_exact_128 = 1'b1; matched_src = PHY_PKT;       exp_pkt = exp_phy_q[0];
      end
      else if (m_req && exp_d2d_req_q[0].has_data && exp_d2d_req_q[0].data === act_data) begin
        found_exact_128 = 1'b1; matched_src = D2D_REQ_PKT;   exp_pkt = exp_d2d_req_q[0];
      end
      else if (m_rar && exp_d2d_rar_q[0].has_data && exp_d2d_rar_q[0].data === act_data) begin
        found_exact_128 = 1'b1; matched_src = D2D_RAR_PKT;   exp_pkt = exp_d2d_rar_q[0];
      end
      else if (m_compl && exp_d2d_compl_q[0].has_data && exp_d2d_compl_q[0].data === act_data) begin
        found_exact_128 = 1'b1; matched_src = D2D_COMPL_PKT; exp_pkt = exp_d2d_compl_q[0];
      end
    end

    // 3b. Otherwise, prefer a 64b (header-only) match
    if (!found_exact_128) begin
      if (m_phy && !exp_phy_q[0].has_data) begin
        found_64 = 1'b1; matched_src = PHY_PKT;       exp_pkt = exp_phy_q[0];
      end
      else if (m_req && !exp_d2d_req_q[0].has_data) begin
        found_64 = 1'b1; matched_src = D2D_REQ_PKT;   exp_pkt = exp_d2d_req_q[0];
      end
      else if (m_rar && !exp_d2d_rar_q[0].has_data) begin
        found_64 = 1'b1; matched_src = D2D_RAR_PKT;   exp_pkt = exp_d2d_rar_q[0];
      end
      else if (m_compl && !exp_d2d_compl_q[0].has_data) begin
        found_64 = 1'b1; matched_src = D2D_COMPL_PKT; exp_pkt = exp_d2d_compl_q[0];
      end
    end

    // 3c. Fallback: first header-matching 128b candidate (reports real data corruption)
    found = found_exact_128 || found_64;
    if (!found) begin
      if (m_phy) begin
        matched_src = PHY_PKT;       exp_pkt = exp_phy_q[0];
      end
      else if (m_req) begin
        matched_src = D2D_REQ_PKT;   exp_pkt = exp_d2d_req_q[0];
      end
      else if (m_rar) begin
        matched_src = D2D_RAR_PKT;   exp_pkt = exp_d2d_rar_q[0];
      end
      else begin
        matched_src = D2D_COMPL_PKT; exp_pkt = exp_d2d_compl_q[0];
      end
    end

    // 4. Consume actual word(s) and score
    if (exp_pkt.has_data) begin
      act_data = act_sb_q[1];
      void'(act_sb_q.pop_front());
      void'(act_sb_q.pop_front());

      if (act_data === exp_pkt.data) begin
        pass_count++;
      end
      else begin
        error_count++;
        `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
          "128b data mismatch for %s (hdr=0x%016h): exp=0x%016h act=0x%016h",
          matched_src.name(), act_hdr, exp_pkt.data, act_data))
      end
    end
    else begin
      void'(act_sb_q.pop_front());
      pass_count++;
    end

    // 5. Pop the completed expected packet from its source queue
    case (matched_src)
      PHY_PKT:       void'(exp_phy_q.pop_front());
      D2D_REQ_PKT:   void'(exp_d2d_req_q.pop_front());
      D2D_RAR_PKT:   void'(exp_d2d_rar_q.pop_front());
      D2D_COMPL_PKT: void'(exp_d2d_compl_q.pop_front());
    endcase

    -> drain_ev;
  end
endfunction

// -----------------------------------------------------------------------------
// flush_on_reset: clears all shadow state, queues, and counters on active-low reset.
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::flush_on_reset();
  cur_state          = RESET;
  cur_send_pattern   = 0;
  cur_progress_stop  = 0;
  in_reset           = 1'b1;
  reset_enter_time   = $realtime;
  allow_inflight_oor = 1'b0;

  pat_detected_seen = 0;
  pat_done_seen = 0;
  pat_words_after_det = 0;
  out_of_rst_words_seen = 0;

  sb_128b_locked = 0;
  sb_locked_src = packet_type_e'(0);

  exp_phy_q.delete();
  exp_d2d_req_q.delete();
  exp_d2d_rar_q.delete();
  exp_d2d_compl_q.delete();
  act_sb_q.delete();

  exp_comp_q.delete();
  act_comp_q.delete();

  exp_uirb_req_q.delete();
  act_uirb_req_q.delete();
  pending_rar_q.delete();

  exp_pat_done_cnt = 0;  act_pat_done_cnt = 0;  
  exp_pat_done_synch_cnt = 0;  act_pat_done_synch_cnt = 0;
  exp_rdi_crd_cnt = 0;   act_rdi_crd_cnt = 0;   
  exp_uie_cnt = 0;       act_uie_cnt = 0;       
  ser_done_cnt = 0;

  -> drain_ev;
endfunction

// -----------------------------------------------------------------------------
// is_drained: returns 1 when all queues are empty and all counter pairs match.
// -----------------------------------------------------------------------------
function bit sbtx_top_scoreboard::is_drained();
  if(
    exp_phy_q.size() == 0 &&
    exp_d2d_req_q.size() == 0 &&
    exp_d2d_rar_q.size() == 0 &&
    exp_d2d_compl_q.size() == 0 &&
    act_sb_q.size() == 0 &&

    exp_comp_q.size() == 0 &&
    act_comp_q.size() == 0 &&

    exp_uirb_req_q.size() == 0 &&
    act_uirb_req_q.size() == 0 &&
    pending_rar_q.size() == 0 &&

    exp_pat_done_cnt == act_pat_done_cnt &&
    exp_pat_done_synch_cnt == act_pat_done_synch_cnt &&
    exp_rdi_crd_cnt == act_rdi_crd_cnt &&
    exp_uie_cnt == act_uie_cnt
  )  return 1'b1;
  else return 1'b0;
endfunction

task sbtx_top_scoreboard::wait_for_drain(time timeout_ns = 100us);
  if(is_drained()) return;

  // if the dut kept hanging, we don't want to wait forever,
  // so we use a watchdog timeout
  fork 
    begin
      fork
        // Wait for drain event to be triggered
        begin
          while(!is_drained()) @(drain_ev);
        end   

        // Watchdog timeout
        begin
          #timeout_ns;
          `uvm_error("SBTX_TOP_Scoreboard", $sformatf("Timeout waiting for drain after %0t", timeout_ns));
        end
      join_any
      disable fork;
    end
  join
endtask

function void sbtx_top_scoreboard::check_queue_empty(string q_name, int q_size);
  if (q_size > 0) begin
    error_count++;
    `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
      "End-of-test leak: %s still holds %0d unmatched item(s)", q_name, q_size))
  end
endfunction

// -----------------------------------------------------------------------------
// check_phase: audits all queues and counter pairs at end of test.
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
    `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
      "Pattern_Done count mismatch: exp=%0d act=%0d", exp_pat_done_cnt, act_pat_done_cnt))
  end
  if (exp_pat_done_synch_cnt != act_pat_done_synch_cnt) begin
    error_count++;
    `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
      "Pattern_Done_Synch count mismatch: exp=%0d act=%0d", exp_pat_done_synch_cnt, act_pat_done_synch_cnt))
  end
  if (exp_rdi_crd_cnt != act_rdi_crd_cnt) begin
    error_count++;
    `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
      "pl_cfg_crd count mismatch: exp=%0d act=%0d", exp_rdi_crd_cnt, act_rdi_crd_cnt))
  end
  if (exp_uie_cnt != act_uie_cnt) begin
    error_count++;
    `uvm_error("SBTX_TOP_Scoreboard", $sformatf(
      "UIE count mismatch: exp=%0d act=%0d", exp_uie_cnt, act_uie_cnt))
  end
endfunction

function void sbtx_top_scoreboard::report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info("SBTX_TOP_SB", "==================================================", UVM_NONE)
  `uvm_info("SBTX_TOP_SB", "         SBTX TOP SCOREBOARD SUMMARY REPORT       ", UVM_NONE)
  `uvm_info("SBTX_TOP_SB", "==================================================", UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  Pass Count          : %0d", pass_count), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  Error Count         : %0d", error_count), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  Pattern_Done        : exp=%0d act=%0d", exp_pat_done_cnt, act_pat_done_cnt), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  Pattern_Done_Synch  : exp=%0d act=%0d", exp_pat_done_synch_cnt, act_pat_done_synch_cnt), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  pl_cfg_crd          : exp=%0d act=%0d", exp_rdi_crd_cnt, act_rdi_crd_cnt), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  UIE                 : exp=%0d act=%0d", exp_uie_cnt, act_uie_cnt), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", $sformatf("  Ser_Done pulses     : %0d", ser_done_cnt), UVM_NONE)
  `uvm_info("SBTX_TOP_SB", "==================================================", UVM_NONE)
endfunction

`endif // SBTX_TOP_SB_SERIAL_IMPL_SVH
