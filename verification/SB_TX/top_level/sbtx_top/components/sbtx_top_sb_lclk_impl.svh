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
// ctrl_mon_loop: tracks LCLK status pulses (credits, UIE, Pattern_Done_Synch, Ser_Done).
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::ctrl_mon_loop();
  sbtx_top_ctrl_sequence_item item;
  bit any_increment = 1'b0;

  forever begin
		sb_ctrl_mon_fifo.get(item);
		any_increment = 1'b0;
		if (item.pl_cfg_crd === 1'b1) begin
			act_rdi_crd_cnt++;
			any_increment = 1'b1;
		end
		if (item.Pattern_Done_Synch === 1'b1) begin
			act_pat_done_synch_cnt++;
			any_increment = 1'b1;
		end
		if (item.UIE === 1'b1) begin
			act_uie_cnt++;
			any_increment = 1'b1;
		end
		if (item.Ser_Done === 1'b1) begin
			ser_done_cnt++;
			any_increment = 1'b1;
		end

		if (any_increment)
			-> drain_ev;
	end
endtask

// -----------------------------------------------------------------------------
// sbrx_comp_mon_loop: captures valid LCLK completion words into act_comp_q.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::sbrx_comp_mon_loop();
  sbtx_top_sbrx_comp_sequence_item item;

  // 0. Skip leading unknown Comp_Vld cycles (e.g. X at t=0) outside main loop
  do begin
    sb_sbrx_comp_mon_fifo.get(item);
  end while ($isunknown(item.Comp_Vld));

  forever begin
    if (item.Comp_Vld === 1'b1) begin
      act_comp_q.push_back(item.Completion_Message);
      try_match_comp();
    end
    sb_sbrx_comp_mon_fifo.get(item);
  end
endtask

// -----------------------------------------------------------------------------
// try_match_comp: in-order comparison of exp_comp_q against act_comp_q.
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_comp();
  logic [DATA_WIDTH-1:0] exp_word;
  logic [DATA_WIDTH-1:0] act_word;

  while (exp_comp_q.size() > 0 && act_comp_q.size() > 0) begin
    exp_word = exp_comp_q.pop_front();
    act_word = act_comp_q.pop_front();

    if (act_word === exp_word) begin
      pass_count++;
    end
    else begin
      error_count++;
      `uvm_error("SBTX_SB", $sformatf(
        "Completion mismatch: exp=0x%016h act=0x%016h", exp_word, act_word))
    end
    -> drain_ev;
  end
endfunction

// -----------------------------------------------------------------------------
// d2d_input_loop: decodes assembled WR_Control packets and predicts expected
// UIRB accesses, completions, credit returns, UIE errors, and SBTX_DATA frames.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::d2d_input_loop();
  wr_control_sbtx_sequence_item item;
  logic [DATA_WIDTH-1:0] hdr;
  logic [DATA_WIDTH-1:0] payload;
  bit                    has_data;
  sb_opcode_e            opcode;
  req_resp_msgcode_e     req_resp_code;
  non_req_resp_msgcode_e non_req_resp_code;
  bit                    is_rar;
  bit                    is_comp;
  bit                    is_msg;
  bit                    is_req_resp;
  bit                    opcode_err;
  bit                    cp_err;
  bit                    dp_err;
  bit                    is_uie;

  forever begin
    // One assembled packet per item from wr_control_sbtx_sequencer::assemble_packet()
    sb_wr_control_pkt_fifo.get(item);

    if (in_reset || item.RST_n === 1'b0 || $isunknown(item.full_header))
      continue;

    hdr      = item.full_header;
    payload  = item.data_payload;
    has_data = item.has_data;
    opcode   = sb_opcode_e'(hdr[4:0]);

    is_rar      = (opcode inside {rar_packets});
    is_comp     = (opcode inside {comp_packets});
    is_msg      = (opcode inside {msg_packets});
    is_req_resp = 1'b0;
    opcode_err  = 1'b0;

    if (is_msg) begin
      if (opcode == SB_MSG_NO_DATA) begin
        if ($cast(req_resp_code, hdr[21:14]))
          is_req_resp = 1'b1;
        else if ($cast(non_req_resp_code, hdr[21:14]))
          is_req_resp = 1'b0;
        else
          opcode_err = 1'b1;
      end
    end
    else if (!(is_rar || is_comp)) begin
      opcode_err = 1'b1;
    end

    // Parity checks matching WR_Control_SBTX.sv
    cp_err = (hdr[62] !== ^hdr[61:0]);
    dp_err = has_data ? (hdr[63] !== ^payload) : (hdr[63] !== 1'b0);
    is_uie = opcode_err || cp_err || dp_err;

    // 1. Data-integrity / illegal-opcode rejection (UIE)
    //    Non-completion rejected packets still return 1 credit via Error_Handler -> Credits_Handler_SBTX
    if (is_uie) begin
      exp_uie_cnt++;
      if (!is_comp)
        exp_rdi_crd_cnt++;
      -> drain_ev;
      continue;
    end

    // 2. Local UIRB RARs (dstid[2] == 0): served in BOTH ACTIVE and non-ACTIVE states per UCIe spec.
    //    (Intentionally flags the known RTL bug where Decoder_SBTX.sv discards local RARs in non-ACTIVE.)
    if (is_rar && !hdr[58]) begin
      uirb_req_t uirb_req;
      uirb_req.is_rd     = (opcode inside {rar_reads});
      uirb_req.is_wr     = (opcode inside {rar_writes});
      uirb_req.addr      = hdr[55:32];
      uirb_req.be        = hdr[21:14];
      uirb_req.orig_hdr  = hdr;
      uirb_req.emit_time = $realtime;
      uirb_req.data      = (uirb_req.is_wr && has_data) ? payload : '0;
      exp_uirb_req_q.push_back(uirb_req);
      pending_rar_q.push_back(uirb_req);
      try_match_uirb();
      continue;
    end

    // 3. Remaining packets in non-ACTIVE states (Completions, Messages, Remote RARs)
    if (cur_state != ACTIVE) begin
      if (is_comp) begin
        // Discarded silently; completions do not return credits
        continue;
      end
      else if (is_rar && hdr[58]) begin
        // Remote RAR -> UR completion header + echoed original header
        exp_comp_q.push_back(format_ur_comp(hdr));
        exp_comp_q.push_back(hdr);
        exp_rdi_crd_cnt++;
        try_match_comp();
      end
      else begin
        // All other non-completion messages discarded, returning 1 credit
        exp_rdi_crd_cnt++;
        -> drain_ev;
      end
    end
    // 4. ACTIVE state: forward ALL Completions, Messages (regardless of dstid[2]), and Remote RARs
    else begin
      if (is_comp) begin
        exp_d2d_compl_q.push_back('{
          header   : hdr,
          data     : has_data ? payload : '0,
          has_data : has_data,
          emit_time: $realtime,
          src_tag  : D2D_COMPL_PKT
        });
        // Completions do not return credits
        try_match_sb();
      end
      else if (is_req_resp) begin
        exp_d2d_req_q.push_back('{
          header   : hdr,
          data     : has_data ? payload : '0,
          has_data : has_data,
          emit_time: $realtime,
          src_tag  : D2D_REQ_PKT
        });
        exp_rdi_crd_cnt++;
        try_match_sb();
      end
      else begin
        // Remote RARs, SB_MSG_WITH_64B_DATA, and non-req/resp SB_MSG_NO_DATA
        exp_d2d_rar_q.push_back('{
          header   : hdr,
          data     : has_data ? payload : '0,
          has_data : has_data,
          emit_time: $realtime,
          src_tag  : D2D_RAR_PKT
        });
        exp_rdi_crd_cnt++;
        try_match_sb();
      end
    end
  end
endtask

// -----------------------------------------------------------------------------
// format_ur_comp: formats a 64-bit UR completion header for a remote RAR.
// -----------------------------------------------------------------------------
function logic [DATA_WIDTH-1:0] sbtx_top_scoreboard::format_ur_comp(logic [DATA_WIDTH-1:0] req_hdr);
  sb_rar_hdr_s  input_value;
  sb_cmpl_hdr_s cmpl_hdr;
  logic ep, cr, dp;

  input_value = sb_rar_hdr_s'(req_hdr);
  cmpl_hdr    = '0;
  ep          = 1'b0;
  cr          = 1'b1;
  dp          = ^input_value;

  cmpl_hdr.opcode = SB_CMPL_WITH_64B_DATA;
  cmpl_hdr.rsvd0  = {8'b0, ep};
  cmpl_hdr.be     = input_value.be;
  cmpl_hdr.tag    = input_value.tag;
  cmpl_hdr.status = UR;
  cmpl_hdr.rsvd2  = {cr, 2'b0};
  cmpl_hdr.cp     = ^{cmpl_hdr.status,
                      cmpl_hdr.tag, cmpl_hdr.be,
                      cmpl_hdr.opcode, ep, cr};
  cmpl_hdr.dp     = dp;

  return cmpl_hdr;
endfunction

// -----------------------------------------------------------------------------
// uirb_mon_loop: captures observed UIRB read/write requests into act_uirb_req_q.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::uirb_mon_loop();
  Decoder_SBTX_uirb_sequence_item item;
  uirb_req_t act_req;

	// // Drop first cycle unknowns (e.g. X at t=0)
	// sb_uirb_mon_fifo.get(item);
	// if ($isunknown(item.uirb_rd_en) || $isunknown(item.uirb_wr_en))
	// 	continue;
	
  forever begin
    sb_uirb_mon_fifo.get(item);
		// Undriven yet
    if ($isunknown(item.uirb_rd_en) || $isunknown(item.uirb_wr_en)) 
      continue;

    if (item.uirb_rd_en === 1'b1 || item.uirb_wr_en === 1'b1) begin
      act_req.is_rd     = (item.uirb_rd_en === 1'b1);
      act_req.is_wr     = (item.uirb_wr_en === 1'b1);
      act_req.addr      = item.uirb_addr;
      act_req.be        = item.uirb_be;
      act_req.data      = act_req.is_wr ? item.uirb_data : '0;
      act_req.orig_hdr  = '0;
      act_req.emit_time = $realtime;
      act_uirb_req_q.push_back(act_req);
      try_match_uirb();
    end
  end
endtask

// -----------------------------------------------------------------------------
// uirb_seqr_loop: pairs reactive UIRB_Done/Resp with pending_rar_q to predict
// SC completion messages and credit returns.
// -----------------------------------------------------------------------------
task sbtx_top_scoreboard::uirb_seqr_loop();
  Decoder_SBTX_uirb_sequence_item item;
  uirb_req_t    req;
  sb_rar_hdr_s  input_value;
  sb_cmpl_hdr_s cmpl_hdr;
  sb_opcode_e   comp_op;
  logic         ep, cr, dp;

  forever begin
    sb_dec_uirb_seqr_fifo.get(item);
    if (item.uirb_done === 1'b1) begin
      if (pending_rar_q.size() == 0) begin
        error_count++;
        `uvm_error("SBTX_SB", "Observed uirb_done with empty pending_rar_q")
        continue;
      end

      req         = pending_rar_q.pop_front();
      input_value = sb_rar_hdr_s'(req.orig_hdr);
      cmpl_hdr    = '0;
      ep          = 1'b0;
      cr          = 1'b0;

      if (req.is_wr) begin
        comp_op = SB_CMPL_NO_DATA;
        dp      = 1'b0;
      end
      else begin
        comp_op = req.orig_hdr[3] ? SB_CMPL_WITH_64B_DATA : SB_CMPL_WITH_32B_DATA;
        dp      = ^item.uirb_resp;
      end

      cmpl_hdr.opcode = comp_op;
      cmpl_hdr.rsvd0  = {8'b0, ep};
      cmpl_hdr.be     = input_value.be;
      cmpl_hdr.tag    = input_value.tag;
      cmpl_hdr.status = SC;
      cmpl_hdr.rsvd2  = {cr, 2'b0};
      cmpl_hdr.cp     = ^{cmpl_hdr.status,
                          cmpl_hdr.tag, cmpl_hdr.be,
                          cmpl_hdr.opcode, ep, cr};
      cmpl_hdr.dp     = dp;

      exp_comp_q.push_back(cmpl_hdr);
      if (req.is_rd)
        exp_comp_q.push_back(item.uirb_resp);

      exp_rdi_crd_cnt++;
      -> drain_ev;
      try_match_comp();
    end
  end
endtask

// -----------------------------------------------------------------------------
// try_match_uirb: in-order comparison of exp_uirb_req_q against act_uirb_req_q.
// -----------------------------------------------------------------------------
function void sbtx_top_scoreboard::try_match_uirb();
  uirb_req_t exp_req;
  uirb_req_t act_req;
  bit        match;

  while (exp_uirb_req_q.size() > 0 && act_uirb_req_q.size() > 0) begin
    exp_req = exp_uirb_req_q.pop_front();
    act_req = act_uirb_req_q.pop_front();

    match = (act_req.is_rd === exp_req.is_rd) &&
            (act_req.is_wr === exp_req.is_wr) &&
            (act_req.addr  === exp_req.addr)  &&
            (act_req.be    === exp_req.be)    &&
            (!exp_req.is_wr || (act_req.data === exp_req.data));

    if (match) begin
      pass_count++;
    end
    else begin
      error_count++;
      `uvm_error("SBTX_SB", $sformatf(
        "UIRB mismatch: exp(rd=%0b wr=%0b addr=0x%06h be=0x%02h data=0x%016h) act(rd=%0b wr=%0b addr=0x%06h be=0x%02h data=0x%016h)",
        exp_req.is_rd, exp_req.is_wr, exp_req.addr, exp_req.be, exp_req.data,
        act_req.is_rd, act_req.is_wr, act_req.addr, act_req.be, act_req.data))
    end
    -> drain_ev;
  end
endfunction

`endif // SBTX_TOP_SB_LCLK_IMPL_SVH
