`ifndef MBRX_TOP_VSEQ_SVH
`define MBRX_TOP_VSEQ_SVH

// Master Configurable Virtual Sequence coordinating MB_RX active & reactive sequencers.
//
// Same-Cycle Reactive UVM Rules Applied:
//   1. All active base sequences (mbrx_top_en_gen_base_seq, mbrx_top_per_lane_base_seq,
//      mbrx_top_err_thresh_base_seq) publish seqr_aport.write(req) BEFORE finish_item(req)
//      to pair with bottom @(drv_cb) drivers.
//   2. Reactive helpers call seqr_fifo.flush(); seqr_fifo.get(rsp); directly after
//      finish_item() with NO dummy drive_idle(1) cycle beforehand (Guardrail #4).
//   3. Single-domain vs CDC (Guardrail #7): same-cycle Re-NBA handoff applies strictly
//      within one clock domain; reactions crossing MBCLK -> LCLK (Comparison_Done) are
//      polled with a configurable watchdog timeout.
//   4. Always trail active sequences with drive_idle() so active pins do not stay HIGH
//      during drain (Guardrail #6).
class mbrx_top_vseq extends uvm_sequence;
  `uvm_object_utils(mbrx_top_vseq)
  `uvm_declare_p_sequencer(mbrx_top_vseqr)

  mbrx_top_vseq_cfg cfg;

  function new(string name = "mbrx_top_vseq");
    super.new(name);
  endfunction

  // ===========================================================================
  // Reactive Sampling & Watchdog Helpers (LCLK Monitor-Fed FIFOs)
  // ===========================================================================
  virtual task sample_demapper_lclk(output Demapper_MBRX_LCLK_sequence_item rsp);
    p_sequencer.demapper_seqr.seqr_fifo.flush();
    p_sequencer.demapper_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_vfe_sync(output toggle_synchronizer_slow_sequence_item rsp);
    p_sequencer.vfe_sync_seqr.seqr_fifo.flush();
    p_sequencer.vfe_sync_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_detec_sync(output toggle_synchronizer_slow_sequence_item rsp);
    p_sequencer.detec_sync_seqr.seqr_fifo.flush();
    p_sequencer.detec_sync_seqr.seqr_fifo.get(rsp);
  endtask

  virtual task sample_comp_done_sync(output data_sync_ra_mbrx_sequence_item rsp);
    p_sequencer.data_sync_ra_seqr.seqr_fifo.flush();
    p_sequencer.data_sync_ra_seqr.seqr_fifo.get(rsp);
  endtask

  // Waits on data_sync_ra_seqr.seqr_fifo (already flushed before the test window)
  // until Comparison_Done (Req_Syn) pulses HIGH on LCLK or watchdog expires.
  virtual task wait_for_comp_done(input int unsigned max_lclk_cycles);
    data_sync_ra_mbrx_sequence_item rsp;
    int unsigned                    lclk_cnt = 0;

    while (lclk_cnt < max_lclk_cycles) begin
      p_sequencer.data_sync_ra_seqr.seqr_fifo.get(rsp);
      lclk_cnt++;
      if (rsp.Req_Syn === 1'b1) begin
        `uvm_info(get_type_name(),
          $sformatf("Observed Comparison_Done on LCLK after %0d LCLK samples (slow_data=16'h%04h)",
                    lclk_cnt, rsp.slow_data),
          UVM_MEDIUM)
        return;
      end
    end

    `uvm_error(get_type_name(),
      $sformatf("WATCHDOG TIMEOUT: Comparison_Done did not assert within %0d LCLK cycles",
                max_lclk_cycles))
  endtask

  // ===========================================================================
  // Phase 1: Hardware Reset & _RESET Bring-Up (Self-Contained Parallel-Safe Start)
  // ===========================================================================
  virtual task run_reset_phase();
    mbrx_top_en_gen_base_seq     en_rst_seq = mbrx_top_en_gen_base_seq::type_id::create("en_rst_seq");
    mbrx_top_per_lane_base_seq   pl_rst_seq = mbrx_top_per_lane_base_seq::type_id::create("pl_rst_seq");
    mbrx_top_err_thresh_base_seq et_rst_seq = mbrx_top_err_thresh_base_seq::type_id::create("et_rst_seq");

    en_rst_seq.cfg        = cfg;
    en_rst_seq.mode       = EN_GEN_MODE_RESET;

    pl_rst_seq.cfg        = cfg;
    pl_rst_seq.mode       = PER_LANE_MODE_IDLE;
    pl_rst_seq.cur_width  = All_Lanes;
    pl_rst_seq.num_cycles = cfg.reset_mbclk_cycles + cfg.post_reset_mbclk_cycles;

    fork
      en_rst_seq.start(p_sequencer.en_gen_seqr);
      pl_rst_seq.start(p_sequencer.per_lane_seqr);
      et_rst_seq.start(p_sequencer.err_thresh_seqr);
    join
  endtask

  // ===========================================================================
  // Helper: Lockstep Idle Cycles Across Both MBCLK Sequencers
  // ===========================================================================
  virtual task run_mb_idle(
    input int unsigned                     cycles,
    input LTSM_states                      state,
    input logic [WIDTH_DEGRADE_LENGTH-1:0] width_val
  );
    mbrx_top_en_gen_base_seq   en_idle = mbrx_top_en_gen_base_seq::type_id::create("en_idle");
    mbrx_top_per_lane_base_seq pl_idle = mbrx_top_per_lane_base_seq::type_id::create("pl_idle");

    en_idle.cfg          = cfg;
    en_idle.mode         = EN_GEN_MODE_IDLE;
    en_idle.target_state = state;
    en_idle.num_cycles   = cycles;

    pl_idle.cfg          = cfg;
    pl_idle.mode         = PER_LANE_MODE_IDLE;
    pl_idle.cur_width    = width_val;
    pl_idle.num_cycles   = cycles;

    fork
      en_idle.start(p_sequencer.en_gen_seqr);
      pl_idle.start(p_sequencer.per_lane_seqr);
    join
  endtask

  // ===========================================================================
  // Phase 2: Section 4.1 Per-Lane ID Tests (_MBINIT_REVERSALMB / _MBINIT_REPAIRMB)
  // ===========================================================================
  virtual task run_plid_phase();
    logic [WIDTH_DEGRADE_LENGTH-1:0] latched_width = All_Lanes;

    foreach (cfg.plid_states[st_i]) begin
      LTSM_states cur_st = cfg.plid_states[st_i];

      foreach (cfg.plid_width_list[w_i]) begin
        logic [WIDTH_DEGRADE_LENGTH-1:0] cur_w = cfg.plid_width_list[w_i];
        logic [WIDTH_DEGRADE_LENGTH-1:0] hold_w;

        // 1. Optional idle Width_Degrade_Update_Sync pulse before starting test
        if (cfg.plid_apply_width_upd) begin
          mbrx_top_en_gen_base_seq   en_wupd = mbrx_top_en_gen_base_seq::type_id::create("en_wupd");
          mbrx_top_per_lane_base_seq pl_wupd = mbrx_top_per_lane_base_seq::type_id::create("pl_wupd");

          en_wupd.cfg          = cfg;
          en_wupd.mode         = EN_GEN_MODE_IDLE;
          en_wupd.target_state = cur_st;
          en_wupd.num_cycles   = cfg.width_upd_cycles + 1;

          pl_wupd.cfg          = cfg;
          pl_wupd.mode         = PER_LANE_MODE_WIDTH_UPD;
          pl_wupd.cur_width    = cur_w;

          fork
            en_wupd.start(p_sequencer.en_gen_seqr);
            pl_wupd.start(p_sequencer.per_lane_seqr);
          join
          latched_width = cur_w;
        end

        // 2. Optional TC_PLID_05: change width_degrade2 while idle with Width_Degrade_Update_Sync = 0
        hold_w = cfg.plid_toggle_width_no_upd ? cfg.plid_no_upd_width_val : latched_width;
        if (cfg.plid_toggle_width_no_upd) begin
          run_mb_idle(2, cur_st, hold_w);
        end

        // 3. Arm Test_Resp_mb_Sync + pre-valid idle gap (Global Rule #2)
        begin
          mbrx_top_en_gen_base_seq   en_arm = mbrx_top_en_gen_base_seq::type_id::create("en_arm");
          mbrx_top_per_lane_base_seq pl_arm = mbrx_top_per_lane_base_seq::type_id::create("pl_arm");

          en_arm.cfg          = cfg;
          en_arm.mode         = EN_GEN_MODE_ARM_TEST_RESP;
          en_arm.target_state = cur_st;

          pl_arm.cfg          = cfg;
          pl_arm.mode         = PER_LANE_MODE_IDLE;
          pl_arm.cur_width    = hold_w;
          pl_arm.num_cycles   = cfg.test_resp_cycles + cfg.pre_valid_idle_cycles;

          fork
            en_arm.start(p_sequencer.en_gen_seqr);
            pl_arm.start(p_sequencer.per_lane_seqr);
          join
        end

        // 4. Drive 2,048-UI Per-Lane ID window in lockstep across MBCLK agents
        begin
          mbrx_top_en_gen_base_seq   en_win = mbrx_top_en_gen_base_seq::type_id::create("en_win");
          mbrx_top_per_lane_base_seq pl_win = mbrx_top_per_lane_base_seq::type_id::create("pl_win");

          en_win.cfg          = cfg;
          en_win.mode         = EN_GEN_MODE_BRINGUP_VALID_WINDOW;
          en_win.target_state = cur_st;
          en_win.num_cycles   = LANE_ID_TEST_CYCLES;

          pl_win.cfg          = cfg;
          pl_win.mode         = PER_LANE_MODE_LANE_ID_WINDOW;
          pl_win.cur_width    = latched_width;

          fork
            en_win.start(p_sequencer.en_gen_seqr);
            pl_win.start(p_sequencer.per_lane_seqr);
          join
        end

        // 5. Flush stale LCLK samples collected during the 2,048-UI window (Comparison_Done_mb
        //    asserts on cycle 2048 and crosses Data_Sync_RA_U0 to LCLK afterward),
        //    trail active window with idle cycle (Guardrail #6), wait reactively for
        //    Comparison_Done on LCLK, then enforce Global Rule #3 (>= 5 MBCLK spacing).
        p_sequencer.data_sync_ra_seqr.seqr_fifo.flush();
        run_mb_idle(1, cur_st, hold_w);
        wait_for_comp_done(cfg.comp_done_timeout_lclk);
        run_mb_idle(cfg.post_comp_done_mbclk_cycles, cur_st, hold_w);
      end
    end
  endtask

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(mbrx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal(get_type_name(), "mbrx_top_vseq_cfg not found in uvm_config_db")
    end

    // Phase 1: Always start with hardware reset + _RESET so tests are independent & parallel-safe
    if (cfg.do_initial_reset) begin
      run_reset_phase();
    end

    // Phase 2: Section 4.1 Per-Lane ID tests
    if (cfg.plid_enable) begin
      run_plid_phase();
    end
  endtask
endclass

`endif // MBRX_TOP_VSEQ_SVH
