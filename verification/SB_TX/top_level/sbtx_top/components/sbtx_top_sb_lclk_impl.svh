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
// [Step B2] SBRX Completion Monitor Loop (LCLK)
// Monitors: Comp_Vld, Completion_Message[63:0] (from sbtx_top_sbrx_comp_agent)
// TODO:
//   - When item.Comp_Vld === 1'b1:
//       push item.Completion_Message onto act_comp_q
//       call try_match_comp()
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
// [Step B2] In-Order Completion Matcher (exp_comp_q vs act_comp_q)
// TODO:
//   - While exp_comp_q.size() > 0 && act_comp_q.size() > 0:
//       pop both heads, compare 64b words
//       on match: pass_count++, -> drain_ev
//       on mismatch: error_count++, `uvm_error with exp vs act hex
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
  logic [DATA_WIDTH-1:0] hdr;
  bit first_item = 1'b1;

  // 0. Skip leading unknown cycles (e.g. X at t=0) outside main loop
  do begin
    sb_wr_control_pkt_fifo.get(item);
  end while ($isunknown(item.FIFO_WR) || $isunknown(item.UIE));

  forever begin
    if (first_item)
      first_item = 1'b0;
    else
      sb_wr_control_pkt_fifo.get(item);

    if(item.UIE === 1'b1) begin
			exp_uie_cnt++;
			-> drain_ev;
			continue;
		end
		if(item.FIFO_WR !== 1'b1)
			continue;

		if(cur_state != ACTIVE) begin
			// Remote D2D packets are only valid in ACTIVE state
			// Completions don't return credits
			if(item.Comp_Marker) begin
				if(item.Data_Marker)
					sb_wr_control_pkt_fifo.get(item); // ignored payload, no push
				continue;
			end
			// UR completion for remote RARs
			else if(item.Reg_Acc_Marker && item.Interface_Message[58]) begin
				exp_comp_q.push_back(format_ur_comp(item.Interface_Message));
				exp_comp_q.push_back(item.Interface_Message);
				if(item.Data_Marker)
					sb_wr_control_pkt_fifo.get(item); // ignored payload, no push
				exp_rdi_crd_cnt++;
				try_match_comp();
			end
			// Discarded remote non-RAR requests still consume payload & return credit
			else if(item.Interface_Message[58]) begin
				if(item.Data_Marker)
					sb_wr_control_pkt_fifo.get(item); // ignored payload, no push
				exp_rdi_crd_cnt++;
				-> drain_ev;
			end
		end
		else begin // ACTIVE state
			// Remote D2D packets (Req / Compl / Remote RAR)
			if(item.Interface_Message[58]) begin
				if(item.Comp_Marker) begin
					if(item.Data_Marker) begin
						hdr = item.Interface_Message;
						sb_wr_control_pkt_fifo.get(item);
						exp_d2d_compl_q.push_back('{
							header   : hdr,
							data     : item.Interface_Message,
							has_data : 1'b1,
							emit_time: $realtime,
							src_tag  : D2D_COMPL_PKT
						});
					end
					else begin
						exp_d2d_compl_q.push_back('{
							header   : item.Interface_Message,
							data     : '0,
							has_data : 1'b0,
							emit_time: $realtime,
							src_tag  : D2D_COMPL_PKT
						});
					end
					// no credit increment
					try_match_sb();
				end
				else if(item.Req_Resp_Marker) begin
					if(item.Data_Marker) begin
						hdr = item.Interface_Message;
						sb_wr_control_pkt_fifo.get(item);
						exp_d2d_req_q.push_back('{
							header   : hdr,
							data     : item.Interface_Message,
							has_data : 1'b1,
							emit_time: $realtime,
							src_tag  : D2D_REQ_PKT
						});
					end
					else begin
						exp_d2d_req_q.push_back('{
							header   : item.Interface_Message,
							data     : '0,
							has_data : 1'b0,
							emit_time: $realtime,
							src_tag  : D2D_REQ_PKT
						});
					end
					exp_rdi_crd_cnt++;
					try_match_sb();
				end
				else if(item.Reg_Acc_Marker) begin
					if(item.Data_Marker) begin
						hdr = item.Interface_Message;
						sb_wr_control_pkt_fifo.get(item);
						exp_d2d_rar_q.push_back('{
							header   : hdr,
							data     : item.Interface_Message,
							has_data : 1'b1,
							emit_time: $realtime,
							src_tag  : D2D_RAR_PKT
						});
					end
					else begin
						exp_d2d_rar_q.push_back('{
							header   : item.Interface_Message,
							data     : '0,
							has_data : 1'b0,
							emit_time: $realtime,
							src_tag  : D2D_RAR_PKT
						});
					end
					exp_rdi_crd_cnt++;
					try_match_sb();
				end
			end
		end

		// Local UIRB RARs served in ACTIVE/non-ACTIVE states
		if(item.Reg_Acc_Marker && !item.Interface_Message[58]) begin
			uirb_req_t uirb_req;
			uirb_req.is_rd     = (item.Interface_Message[4:0] inside {rar_reads});
			uirb_req.is_wr     = (item.Interface_Message[4:0] inside {rar_writes});
			uirb_req.addr      = item.Interface_Message[55:32];
			uirb_req.be        = item.Interface_Message[21:14];
			uirb_req.orig_hdr  = item.Interface_Message;
			uirb_req.emit_time = $realtime;
			if(uirb_req.is_wr && item.Data_Marker) begin
				sb_wr_control_pkt_fifo.get(item);
				uirb_req.data = item.Interface_Message;
			end
			else begin
				uirb_req.data = '0;
			end
			exp_uirb_req_q.push_back(uirb_req);
			pending_rar_q.push_back(uirb_req);
			try_match_uirb();
		end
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
// [Step B4] UIRB Output Monitor Loop (LCLK)
// Monitors: UIRB_RD_EN, UIRB_WR_EN, UIRB_Addr[23:0], UIRB_BE[7:0], UIRB_Data[63:0]
// TODO:
//   - When item.uirb_rd_en === 1'b1 || item.uirb_wr_en === 1'b1:
//       pack uirb_req_t and push onto act_uirb_req_q
//       call try_match_uirb()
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
// [Step B4] In-Order UIRB Request Matcher (exp_uirb_req_q vs act_uirb_req_q)
// TODO:
//   - While exp_uirb_req_q.size() > 0 && act_uirb_req_q.size() > 0:
//       pop both heads, compare is_rd, is_wr, addr, be (and data for writes)
//       on match: pass_count++, -> drain_ev
//       on mismatch: error_count++, `uvm_error with exp vs act fields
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
