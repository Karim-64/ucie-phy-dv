`ifndef FSM_SBTX_SUBSCRIBER_SVH
`define FSM_SBTX_SUBSCRIBER_SVH

class fsm_sbtx_subscriber extends uvm_subscriber #(fsm_sbtx_sequence_item);
  `uvm_component_utils(fsm_sbtx_subscriber)

  // Transaction currently being sampled
  fsm_sbtx_sequence_item cov_tr;

  // TLM port for SB_RST_n & Pattern_Detected from sbrx_sbinit sequencer
  uvm_analysis_export   #(sbtx_top_sbrx_sbinit_sequence_item) sub_sbrx_aexp;
  uvm_tlm_analysis_fifo #(sbtx_top_sbrx_sbinit_sequence_item) sub_sbrx_fifo;
  sbtx_top_sbrx_sbinit_sequence_item latest_sbrx_item;

  // -------------------------------------------------------------------------
  // Lightweight Black-Box Protocol Tracker Enums & State
  // -------------------------------------------------------------------------
  typedef enum logic [2:0] {
    ST_IDLE                = 3'b000,
    ST_PATTERN_OPERATIONAL = 3'b001,
    ST_PATTERN_OFF         = 3'b010,
    ST_PATTERN_DETECTED    = 3'b011,
    ST_SERIALIZE           = 3'b100
  } cov_state_e;

  typedef enum bit [2:0] {
    SUB_NONE          = 3'd0,
    SUB_MID_64UI      = 3'd1,
    SUB_MID_32UI      = 3'd2,
    SUB_EXACT_A32     = 3'd3,
    SUB_EXACT_PALM    = 3'd4,
    SUB_IN_GUARD_BAND = 3'd5,
    SUB_EXACT_A1MS    = 3'd6
  } pr_subphase_e;

  typedef enum bit [1:0] {
    ALM_NONE = 2'd0,
    ALM_32   = 2'd1,
    ALM_PALM = 2'd2,
    ALM_1MS  = 2'd3
  } pr_alarm_e;

  typedef enum bit [1:0] {
    ORIG_OUT_RESET      = 2'd0,
    ORIG_FIFO_1PH       = 2'd1,
    ORIG_FIFO_2PH_HDR   = 2'd2,
    ORIG_FIFO_2PH_DATA  = 2'd3
  } frame_origin_e;

  typedef enum bit [1:0] {
    LOCK_STANDBY      = 2'd0,
    LOCK_POST_TIMEOUT = 2'd1,
    LOCK_SOFT_REENTRY = 2'd2
  } lockout_ctx_e;

  typedef enum bit [1:0] {
    GUARD_NONE        = 2'd0,
    GUARD_BAND_HOLD   = 2'd1,
    GUARD_NEXT_RESUME = 2'd2
  } patt_guard_e;

  typedef enum bit [1:0] {
    CTRL_NONE             = 2'd0,
    CTRL_OPCODE_IN_SER    = 2'd1,
    CTRL_SP_DROP_PATT_OP  = 2'd2,
    CTRL_SP_DROP_PATT_OFF = 2'd3
  } mid_ctrl_e;

  typedef enum bit [1:0] {
    REENTRY_NONE         = 2'd0,
    REENTRY_RETURNED     = 2'd1,
    REENTRY_LOCKOUT_OK   = 2'd2,
    REENTRY_FRESH_PATT   = 2'd3
  } soft_reentry_e;

  typedef enum bit [2:0] {
    OUT_ALL_ZERO_RST   = 3'd0,
    OUT_IDLE_QUIET     = 3'd1,
    OUT_FIFO_RD_ONLY   = 3'd2,
    OUT_RESET_ONLY     = 3'd3,
    OUT_PATT_GEN_ACT   = 3'd4,
    OUT_SER_EN_ACT     = 3'd5,
    OUT_PATT_CYC_DONE  = 3'd6,
    OUT_SER_DONE_PULSE = 3'd7
  } out_proto_e;

  // Tracker state variables
  cov_state_e    cur_state          = ST_IDLE;
  cov_state_e    nxt_state          = ST_IDLE;
  cov_state_e    rst_state_snap     = ST_IDLE;

  bit            patt_done          = 1'b0;
  bit            patt_detected      = 1'b0;
  int unsigned   timer_cnt          = 0;
  int unsigned   patt_cnt           = 0;
  bit            in_idle_gap        = 1'b0;
  bit            early_stop         = 1'b0;
  bit            saw_patt_alarm_win = 1'b0;
  bit            prev_send_pattern  = 1'b0;
  logic [2:0]    prev_opcode        = OPCODE_RESET;

  // Frame / FIFO tracking
  bit            frame_is_fifo      = 1'b0;
  bit            latched_dm         = 1'b0;
  bit            expect_2ph_data    = 1'b0;
  frame_origin_e frame_origin       = ORIG_OUT_RESET;
  bit            has_prev_fifo_pop  = 1'b0;
  int unsigned   fifo_idle_cycles   = 0;
  int unsigned   sampled_fifo_gap   = 0;

  // Context flags for coverpoints
  bit            first_patt_recev_evt = 1'b0;
  pr_subphase_e  pr_subphase          = SUB_NONE;
  pr_alarm_e     pr_alarm             = ALM_NONE;
  patt_guard_e   patt_guard_evt       = GUARD_NONE;
  bit            timeout_8ms_evt      = 1'b0;
  lockout_ctx_e  lockout_ctx          = LOCK_STANDBY;
  bit            post_timeout_flag    = 1'b0;
  bit            left_reset_sbinit    = 1'b0;
  bit            soft_reentry_active  = 1'b0;
  soft_reentry_e soft_reentry_evt     = REENTRY_NONE;
  mid_ctrl_e     mid_ctrl_evt         = CTRL_NONE;
  bit            mid_ser_sp_drop_evt  = 1'b0;
  out_proto_e    out_proto_evt        = OUT_IDLE_QUIET;
  bit            illegal_mutex_hit    = 1'b0;

  // =========================================================================
  // Covergroup 1: FSM States, Transitions, Async Reset & Soft Re-Entry
  // =========================================================================
  covergroup cg_fsm_states_trans;
    option.per_instance = 1;

    cp_state: coverpoint cur_state iff (cov_tr.RST_n) {
      bins IDLE                = {ST_IDLE};
      bins Pattern_Operational = {ST_PATTERN_OPERATIONAL};
      bins Pattern_Off         = {ST_PATTERN_OFF};
      bins Pattern_Detected    = {ST_PATTERN_DETECTED};
      bins SERIALIZE           = {ST_SERIALIZE};
    }

    cp_state_trans: coverpoint cur_state iff (cov_tr.RST_n) {
      bins IDLE_to_Patt_Op     = (ST_IDLE                => ST_PATTERN_OPERATIONAL);
      bins IDLE_to_Patt_Det    = (ST_IDLE                => ST_PATTERN_DETECTED);
      bins IDLE_to_SER         = (ST_IDLE                => ST_SERIALIZE);
      bins Patt_Op_to_Patt_Off = (ST_PATTERN_OPERATIONAL => ST_PATTERN_OFF);
      bins Patt_Op_to_Patt_Det = (ST_PATTERN_OPERATIONAL => ST_PATTERN_DETECTED);
      bins Patt_Off_to_Patt_Op = (ST_PATTERN_OFF         => ST_PATTERN_OPERATIONAL);
      bins Patt_Off_to_Patt_Det= (ST_PATTERN_OFF         => ST_PATTERN_DETECTED);
      bins Patt_Off_to_IDLE    = (ST_PATTERN_OFF         => ST_IDLE);
      bins Patt_Det_to_IDLE    = (ST_PATTERN_DETECTED    => ST_IDLE);
      bins SER_to_IDLE         = (ST_SERIALIZE           => ST_IDLE);
    }

    cp_rst_in_state: coverpoint rst_state_snap iff (!cov_tr.RST_n) {
      bins rst_in_IDLE                = {ST_IDLE};
      bins rst_in_Pattern_Operational = {ST_PATTERN_OPERATIONAL};
      bins rst_in_Pattern_Off         = {ST_PATTERN_OFF};
      bins rst_in_Pattern_Detected    = {ST_PATTERN_DETECTED};
      bins rst_in_SERIALIZE           = {ST_SERIALIZE};
    }

    cp_soft_reentry: coverpoint soft_reentry_evt iff (cov_tr.RST_n && (soft_reentry_evt != REENTRY_NONE)) {
      bins reentry_returned   = {REENTRY_RETURNED};
      bins reentry_lockout_ok = {REENTRY_LOCKOUT_OK};
      bins reentry_fresh_patt = {REENTRY_FRESH_PATT};
    }
  endgroup : cg_fsm_states_trans

  // =========================================================================
  // Covergroup 2: SBINIT Training, Patt_Recev Timing, Guard Band & 8ms Timeout
  // =========================================================================
  covergroup cg_sbinit_training;
    option.per_instance = 1;

    cp_patt_recev_state: coverpoint cur_state iff (cov_tr.RST_n && first_patt_recev_evt) {
      bins IDLE                = {ST_IDLE};
      bins Pattern_Operational = {ST_PATTERN_OPERATIONAL};
      bins Pattern_Off         = {ST_PATTERN_OFF};
    }

    cp_patt_recev_subphase: coverpoint pr_subphase
      iff (cov_tr.RST_n && (cur_state == ST_PATTERN_OPERATIONAL) && cov_tr.Patt_Recev && (pr_subphase != SUB_NONE)) {
      bins mid_64ui_active   = {SUB_MID_64UI};
      bins mid_32ui_idle     = {SUB_MID_32UI};
      bins exact_alarm_32    = {SUB_EXACT_A32};
      bins exact_patt_alarm  = {SUB_EXACT_PALM};
      bins in_32c_guard_band = {SUB_IN_GUARD_BAND};
      bins exact_alarm_1ms   = {SUB_EXACT_A1MS};
    }

    cp_patt_recev_interval: coverpoint timer_cnt
      iff (cov_tr.RST_n && cov_tr.Patt_Recev &&
           ((cur_state == ST_PATTERN_OPERATIONAL) || (cur_state == ST_PATTERN_OFF))) {
      bins interval_0           = {0};
      bins mid_intervals_1_to_6 = {[1:6]};
      bins final_8th_interval_7 = {7};
    }

    cp_timeout_8ms: coverpoint timeout_8ms_evt iff (cov_tr.RST_n && timeout_8ms_evt) {
      bins timeout_8ms_abort = {1'b1};
    }

    cp_patt_alarm_guard: coverpoint patt_guard_evt iff (cov_tr.RST_n && (patt_guard_evt != GUARD_NONE)) {
      bins guard_band_hold    = {GUARD_BAND_HOLD};
      bins next_window_resume = {GUARD_NEXT_RESUME};
    }

    cp_post_detect_cnt: coverpoint patt_cnt
      iff (cov_tr.RST_n && (cur_state == ST_PATTERN_DETECTED) && cov_tr.alarm_32) {
      bins iter_0                     = {0};
      bins iter_1                     = {1};
      bins iter_2                     = {2};
      bins iter_3_with_Patt_Cycle_Done = {3} iff (cov_tr.Patt_Cycle_Done);
    }

    cp_pr_alarm_state: coverpoint cur_state
      iff (cov_tr.RST_n && cov_tr.Patt_Recev && (pr_alarm != ALM_NONE)) {
      bins Pattern_Operational = {ST_PATTERN_OPERATIONAL};
      bins Pattern_Off         = {ST_PATTERN_OFF};
    }

    cp_pr_alarm_type: coverpoint pr_alarm
      iff (cov_tr.RST_n && cov_tr.Patt_Recev && (pr_alarm != ALM_NONE)) {
      bins alarm_32   = {ALM_32};
      bins patt_alarm = {ALM_PALM};
      bins alarm_1ms  = {ALM_1MS};
    }

    cx_patt_recev_x_alarms: cross cp_pr_alarm_state, cp_pr_alarm_type {
      ignore_bins off_no_a32  = binsof(cp_pr_alarm_state.Pattern_Off) && binsof(cp_pr_alarm_type.alarm_32);
      ignore_bins off_no_palm = binsof(cp_pr_alarm_state.Pattern_Off) && binsof(cp_pr_alarm_type.patt_alarm);
    }
  endgroup : cg_sbinit_training

  // =========================================================================
  // Covergroup 3: FWFT FIFO Framing, Data_Marker_Out, Ser_Done & Turnaround
  // =========================================================================
  covergroup cg_fifo_serialize;
    option.per_instance = 1;

    cp_fifo_rd_context: coverpoint (cov_tr.OPCODE == OPCODE_SBINIT)
      iff (cov_tr.RST_n && cov_tr.FIFO_RD) {
      bins SBINIT_done = {1'b1} iff (patt_done && !cov_tr.Send_Pattern);
      bins post_SBINIT = {1'b0} iff (cov_tr.OPCODE != OPCODE_RESET);
    }

    cp_data_marker_latched: coverpoint cov_tr.Data_Marker_Out
      iff (cov_tr.RST_n && cov_tr.FIFO_RD) {
      bins single_or_final_0  = {1'b0};
      bins two_phase_header_1 = {1'b1};
    }

    cp_frame_origin: coverpoint frame_origin
      iff (cov_tr.RST_n && (cur_state == ST_SERIALIZE) && cov_tr.alarm_32) {
      bins Out_Reset_Mess   = {ORIG_OUT_RESET};
      bins FIFO_1phase      = {ORIG_FIFO_1PH};
      bins FIFO_2phase_hdr  = {ORIG_FIFO_2PH_HDR};
      bins FIFO_2phase_data = {ORIG_FIFO_2PH_DATA};
    }

    cp_ser_done_outcome: coverpoint cov_tr.Ser_Done
      iff (cov_tr.RST_n && (cur_state == ST_SERIALIZE) && cov_tr.alarm_32) {
      bins ser_done_0 = {1'b0};
      bins ser_done_1 = {1'b1};
    }

    cx_origin_x_ser_done: cross cp_frame_origin, cp_ser_done_outcome {
      illegal_bins out_reset_bad = binsof(cp_frame_origin.Out_Reset_Mess)   && binsof(cp_ser_done_outcome.ser_done_1);
      illegal_bins hdr_2ph_bad   = binsof(cp_frame_origin.FIFO_2phase_hdr)  && binsof(cp_ser_done_outcome.ser_done_1);
      illegal_bins fifo_1ph_bad  = binsof(cp_frame_origin.FIFO_1phase)      && binsof(cp_ser_done_outcome.ser_done_0);
      illegal_bins data_2ph_bad  = binsof(cp_frame_origin.FIFO_2phase_data) && binsof(cp_ser_done_outcome.ser_done_0);
    }

    cp_fifo_turnaround: coverpoint sampled_fifo_gap
      iff (cov_tr.RST_n && cov_tr.FIFO_RD && has_prev_fifo_pop) {
      bins back_to_back_97c    = {0};
      bins short_bubble_1_to_8c = {[1:8]};
      bins long_bubble_gt_8c   = {[9:$]};
    }
  endgroup : cg_fifo_serialize

  // =========================================================================
  // Covergroup 4: Priority Arbitration, Negative Controls & Mid-Flight Changes
  // =========================================================================
  covergroup cg_priority_and_arbitration;
    option.per_instance = 1;

    cp_idle_lockout: coverpoint lockout_ctx
      iff (cov_tr.RST_n && (cur_state == ST_IDLE) &&
           ((cov_tr.OPCODE == OPCODE_RESET) || ((cov_tr.OPCODE == OPCODE_SBINIT) && !patt_done)) &&
           !cov_tr.Empty_Flag && !cov_tr.FIFO_RD) {
      bins standby_empty0      = {LOCK_STANDBY};
      bins post_timeout_empty0 = {LOCK_POST_TIMEOUT};
      bins soft_reentry_empty0 = {LOCK_SOFT_REENTRY};
    }

    cp_idle_prio_clash: coverpoint patt_done
      iff (cov_tr.RST_n && (cur_state == ST_IDLE) && (cov_tr.OPCODE == OPCODE_SBINIT) &&
           cov_tr.Send_Pattern && !cov_tr.Empty_Flag && !cov_tr.FIFO_RD) {
      bins PattDone_0_patt_wins      = {1'b0};
      bins PattDone_1_out_reset_wins = {1'b1};
    }

    // RESET (3'b000) quiescent verification (ignores Send_Pattern & non-empty FIFO)
    cp_reset_opcode_quiescent: coverpoint {cov_tr.Send_Pattern, !cov_tr.Empty_Flag}
      iff (cov_tr.RST_n && (cur_state == ST_IDLE) && (cov_tr.OPCODE == OPCODE_RESET) &&
           !cov_tr.FIFO_RD && !cov_tr.Out_Reset_Mess && !cov_tr.Start_1ms && !cov_tr.Patt_Gen_En) {
      bins quiet_idle         = {2'b00};
      bins quiet_with_fifo    = {2'b01};
      bins quiet_with_sp      = {2'b10};
      bins quiet_with_sp_fifo = {2'b11};
    }

    // Universal_pkg 3-bit post-SBINIT LTSM_state OPCODE encodings (MBINIT..TRAINERROR)
    cp_non_sbinit_send_patt: coverpoint cov_tr.OPCODE
      iff (cov_tr.RST_n && (cov_tr.OPCODE != OPCODE_RESET) && (cov_tr.OPCODE != OPCODE_SBINIT) &&
           cov_tr.Send_Pattern &&
           (cov_tr.FIFO_RD || ((cur_state == ST_SERIALIZE) && cov_tr.alarm_32 && cov_tr.Ser_Done))) {
      bins mbinit_3b010     = {OPCODE_MBINIT};
      bins mbtrain_3b011    = {OPCODE_MBTRAIN};
      bins linkinit_3b100   = {OPCODE_LINKINIT};
      bins active_3b101     = {OPCODE_ACTIVE};
      bins phyretrain_3b110 = {OPCODE_PHYRETRAIN};
      bins trainerror_3b111 = {OPCODE_TRAINERROR};
    }

    cp_mid_ser_send_patt_drop: coverpoint frame_is_fifo
      iff (cov_tr.RST_n && mid_ser_sp_drop_evt) {
      bins Out_Reset_Mess_frame = {1'b0};
      bins FIFO_frame           = {1'b1};
    }

    cp_mid_flight_ctrl_change: coverpoint mid_ctrl_evt
      iff (cov_tr.RST_n && (mid_ctrl_evt != CTRL_NONE)) {
      bins opcode_change_in_serialize = {CTRL_OPCODE_IN_SER};
      bins send_patt_drop_in_patt_op  = {CTRL_SP_DROP_PATT_OP};
      bins send_patt_drop_in_patt_off = {CTRL_SP_DROP_PATT_OFF};
    }
  endgroup : cg_priority_and_arbitration

  // =========================================================================
  // Covergroup 5: Output Mutual Exclusion & Protocol Safety
  // =========================================================================
  covergroup cg_outputs_protocol;
    option.per_instance = 1;

    cp_output_mutual_excl: coverpoint out_proto_evt {
      bins all_zero_reset    = {OUT_ALL_ZERO_RST};
      bins idle_quiet        = {OUT_IDLE_QUIET};
      bins fifo_rd_only      = {OUT_FIFO_RD_ONLY};
      bins out_reset_only    = {OUT_RESET_ONLY};
      bins patt_gen_active   = {OUT_PATT_GEN_ACT};
      bins ser_en_active     = {OUT_SER_EN_ACT};
      bins patt_cycle_done   = {OUT_PATT_CYC_DONE};
      bins ser_done_pulse    = {OUT_SER_DONE_PULSE};
    }

    cp_illegal_mutex: coverpoint illegal_mutex_hit {
      bins clean = {1'b0};
      illegal_bins overlap_violation = {1'b1};
    }
  endgroup : cg_outputs_protocol

  // -------------------------------------------------------------------------
  // Constructor
  // -------------------------------------------------------------------------
  function new(string name = "fsm_sbtx_subscriber", uvm_component parent = null);
    super.new(name, parent);
    cov_tr                      = fsm_sbtx_sequence_item::type_id::create("cov_tr");
    cg_fsm_states_trans         = new();
    cg_sbinit_training          = new();
    cg_fifo_serialize           = new();
    cg_priority_and_arbitration = new();
    cg_outputs_protocol         = new();
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sub_sbrx_aexp    = new("sub_sbrx_aexp", this);
    sub_sbrx_fifo    = new("sub_sbrx_fifo", this);
    latest_sbrx_item = null;
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sub_sbrx_aexp.connect(sub_sbrx_fifo.analysis_export);
  endfunction : connect_phase

  // -------------------------------------------------------------------------
  // Reset helper for internal coverage tracker
  // -------------------------------------------------------------------------
  function void reset_tracker();
    cur_state          = ST_IDLE;
    nxt_state          = ST_IDLE;
    patt_done          = 1'b0;
    patt_detected      = 1'b0;
    timer_cnt          = 0;
    patt_cnt           = 0;
    in_idle_gap        = 1'b0;
    early_stop         = 1'b0;
    saw_patt_alarm_win = 1'b0;
    frame_is_fifo      = 1'b0;
    latched_dm         = 1'b0;
    expect_2ph_data    = 1'b0;
    frame_origin       = ORIG_OUT_RESET;
    has_prev_fifo_pop  = 1'b0;
    fifo_idle_cycles   = 0;
    sampled_fifo_gap   = 0;
    post_timeout_flag  = 1'b0;
    left_reset_sbinit  = 1'b0;
    soft_reentry_active = 1'b0;
  endfunction : reset_tracker

  // -------------------------------------------------------------------------
  // Analysis write() callback — sample all 5 VPlan covergroups
  // -------------------------------------------------------------------------
  function void write(fsm_sbtx_sequence_item t);
    sbtx_top_sbrx_sbinit_sequence_item sbrx_tmp;
    if (t == null) begin
      `uvm_error("FSM_SBTX_COV", "Received a null transaction")
      return;
    end

    while (sub_sbrx_fifo.try_get(sbrx_tmp)) latest_sbrx_item = sbrx_tmp;
    if (latest_sbrx_item != null) begin
      t.RST_n      = latest_sbrx_item.SB_RST_n;
      t.Patt_Recev = latest_sbrx_item.Pattern_Detected;
    end

    cov_tr = t;

    // 1. Handle Async Reset sampling (cp_rst_in_state + all_zero_reset)
    if (!t.RST_n) begin
      rst_state_snap    = cur_state;
      illegal_mutex_hit = (t.Patt_Gen_En && t.Ser_En) || (t.FIFO_RD && t.Out_Reset_Mess);
      out_proto_evt     = ({t.Start_1ms, t.Ser_En, t.Patt_Gen_En, t.FIFO_RD,
                            t.Patt_Cycle_Done, t.Out_Reset_Mess, t.Ser_Done} == 7'b0)
                          ? OUT_ALL_ZERO_RST : OUT_IDLE_QUIET;

      cg_fsm_states_trans.sample();
      cg_outputs_protocol.sample();

      reset_tracker();
      prev_send_pattern = t.Send_Pattern;
      prev_opcode       = t.OPCODE;
      return;
    end

    // 2. Compute per-cycle coverage event flags BEFORE advancing state
    first_patt_recev_evt = (t.OPCODE == OPCODE_SBINIT) && !patt_done &&
                           !patt_detected && t.Patt_Recev &&
                           (cur_state inside {ST_IDLE, ST_PATTERN_OPERATIONAL, ST_PATTERN_OFF});

    // Patt_Recev sub-phase inside Pattern_Operational
    pr_subphase = SUB_NONE;
    if ((cur_state == ST_PATTERN_OPERATIONAL) && t.Patt_Recev) begin
      if (t.alarm_1ms)
        pr_subphase = SUB_EXACT_A1MS;
      else if (t.patt_alarm)
        pr_subphase = SUB_EXACT_PALM;
      else if (t.alarm_32)
        pr_subphase = SUB_EXACT_A32;
      else if (early_stop)
        pr_subphase = SUB_IN_GUARD_BAND;
      else if (in_idle_gap || t.alarm_64)
        pr_subphase = SUB_MID_32UI;
      else
        pr_subphase = SUB_MID_64UI;
    end

    // Patt_Recev x active alarms
    pr_alarm = ALM_NONE;
    if (t.Patt_Recev) begin
      if (t.alarm_1ms)
        pr_alarm = ALM_1MS;
      else if (t.patt_alarm)
        pr_alarm = ALM_PALM;
      else if (t.alarm_32)
        pr_alarm = ALM_32;
    end

    // 8 ms timeout event
    timeout_8ms_evt = (cur_state == ST_PATTERN_OFF) &&
                      (timer_cnt == TIMER_CYCLES - 1) &&
                      t.alarm_1ms && !t.Patt_Recev && !patt_detected &&
                      !t.Patt_Cycle_Done;

    // patt_alarm guard band & next-window resume
    patt_guard_evt = GUARD_NONE;
    if (cur_state == ST_PATTERN_OPERATIONAL) begin
      if ((early_stop || t.patt_alarm) && !t.Patt_Gen_En && t.Start_1ms)
        patt_guard_evt = GUARD_BAND_HOLD;
      else if (saw_patt_alarm_win && t.Patt_Gen_En && !in_idle_gap && !early_stop) begin
        patt_guard_evt     = GUARD_NEXT_RESUME;
        saw_patt_alarm_win = 1'b0;
      end
    end

    // Soft re-entry tracking (SBINIT -> post-SBINIT/RESET -> SBINIT without RST_n)
    soft_reentry_evt = REENTRY_NONE;
    if ((prev_opcode == OPCODE_SBINIT) && (t.OPCODE != OPCODE_SBINIT)) begin
      left_reset_sbinit = 1'b1;
    end else if (left_reset_sbinit && (prev_opcode != OPCODE_SBINIT) && (t.OPCODE == OPCODE_SBINIT)) begin
      soft_reentry_active = 1'b1;
      soft_reentry_evt    = REENTRY_RETURNED;
    end

    if (soft_reentry_active && (cur_state == ST_IDLE) && (t.OPCODE == OPCODE_SBINIT)) begin
      if (!patt_done && !t.Empty_Flag && !t.FIFO_RD && !t.Send_Pattern)
        soft_reentry_evt = REENTRY_LOCKOUT_OK;
      else if (!patt_done && t.Send_Pattern && !t.Patt_Recev && !patt_detected)
        soft_reentry_evt = REENTRY_FRESH_PATT;
    end

    // IDLE lockout context
    if (soft_reentry_active)
      lockout_ctx = LOCK_SOFT_REENTRY;
    else if (post_timeout_flag)
      lockout_ctx = LOCK_POST_TIMEOUT;
    else
      lockout_ctx = LOCK_STANDBY;

    // Mid-SERIALIZE Send_Pattern drop & abrupt mid-flight control changes
    mid_ser_sp_drop_evt = (cur_state == ST_SERIALIZE) && prev_send_pattern && !t.Send_Pattern;

    mid_ctrl_evt = CTRL_NONE;
    if ((cur_state == ST_SERIALIZE) && (t.OPCODE != prev_opcode))
      mid_ctrl_evt = CTRL_OPCODE_IN_SER;
    else if ((cur_state == ST_PATTERN_OPERATIONAL) && prev_send_pattern && !t.Send_Pattern)
      mid_ctrl_evt = CTRL_SP_DROP_PATT_OP;
    else if ((cur_state == ST_PATTERN_OFF) && prev_send_pattern && !t.Send_Pattern)
      mid_ctrl_evt = CTRL_SP_DROP_PATT_OFF;

    // FIFO turnaround gap snapshot on FIFO_RD
    if (t.FIFO_RD && has_prev_fifo_pop)
      sampled_fifo_gap = fifo_idle_cycles;

    // Output protocol & mutual exclusion classification
    illegal_mutex_hit = (t.Patt_Gen_En && t.Ser_En) || (t.FIFO_RD && t.Out_Reset_Mess);
    if (t.Patt_Cycle_Done)
      out_proto_evt = OUT_PATT_CYC_DONE;
    else if (t.Ser_Done)
      out_proto_evt = OUT_SER_DONE_PULSE;
    else if (t.FIFO_RD)
      out_proto_evt = OUT_FIFO_RD_ONLY;
    else if (t.Out_Reset_Mess)
      out_proto_evt = OUT_RESET_ONLY;
    else if (t.Patt_Gen_En)
      out_proto_evt = OUT_PATT_GEN_ACT;
    else if (t.Ser_En)
      out_proto_evt = OUT_SER_EN_ACT;
    else
      out_proto_evt = OUT_IDLE_QUIET;

    // 3. Sample all 5 covergroups on current cycle
    cg_fsm_states_trans.sample();
    cg_sbinit_training.sample();
    cg_fifo_serialize.sample();
    cg_priority_and_arbitration.sample();
    cg_outputs_protocol.sample();

    // 4. Advance lightweight tracker state (mirrors spec-compliant ref_model)
    nxt_state = cur_state;

    case (cur_state)
      ST_IDLE: begin
        if (has_prev_fifo_pop && !t.FIFO_RD)
          fifo_idle_cycles++;

        case (t.OPCODE)
          OPCODE_RESET: begin
            nxt_state = ST_IDLE;
          end

          OPCODE_SBINIT: begin
            if (patt_done) begin
              if (t.Send_Pattern) begin
                nxt_state       = ST_SERIALIZE;
                frame_is_fifo   = 1'b0;
                latched_dm      = 1'b0;
                frame_origin    = ORIG_OUT_RESET;
                in_idle_gap     = 1'b0;
              end else if (!t.Empty_Flag) begin
                nxt_state         = ST_SERIALIZE;
                frame_is_fifo     = 1'b1;
                latched_dm        = t.Data_Marker_Out;
                frame_origin      = t.Data_Marker_Out ? ORIG_FIFO_2PH_HDR :
                                    (expect_2ph_data  ? ORIG_FIFO_2PH_DATA : ORIG_FIFO_1PH);
                expect_2ph_data   = t.Data_Marker_Out;
                in_idle_gap       = 1'b0;
                has_prev_fifo_pop = 1'b1;
                fifo_idle_cycles  = 0;
              end
            end else begin
              if (t.Patt_Recev)
                patt_detected = 1'b1;

              if (t.Send_Pattern) begin
                post_timeout_flag = 1'b0;
                if (t.Patt_Recev || patt_detected) begin
                  nxt_state     = ST_PATTERN_DETECTED;
                  patt_detected = 1'b1;
                  timer_cnt     = 0;
                  patt_cnt      = 0;
                  in_idle_gap   = 1'b0;
                  early_stop    = 1'b0;
                end else begin
                  nxt_state           = ST_PATTERN_OPERATIONAL;
                  timer_cnt           = 0;
                  in_idle_gap         = 1'b0;
                  early_stop          = 1'b0;
                  soft_reentry_active = 1'b0;
                end
              end
            end
          end

          default: begin
            if (!t.Empty_Flag) begin
              nxt_state         = ST_SERIALIZE;
              frame_is_fifo     = 1'b1;
              latched_dm        = t.Data_Marker_Out;
              frame_origin      = t.Data_Marker_Out ? ORIG_FIFO_2PH_HDR :
                                  (expect_2ph_data  ? ORIG_FIFO_2PH_DATA : ORIG_FIFO_1PH);
              expect_2ph_data   = t.Data_Marker_Out;
              in_idle_gap       = 1'b0;
              has_prev_fifo_pop = 1'b1;
              fifo_idle_cycles  = 0;
            end
          end
        endcase
      end

      ST_PATTERN_OPERATIONAL: begin
        if (t.Patt_Recev)
          patt_detected = 1'b1;

        if (t.alarm_1ms) begin
          if (early_stop || t.patt_alarm)
            saw_patt_alarm_win = 1'b1;
          nxt_state   = ST_PATTERN_OFF;
          in_idle_gap = 1'b0;
          early_stop  = 1'b0;
          timer_cnt   = (timer_cnt == TIMER_CYCLES - 1) ? 0 : (timer_cnt + 1);
        end else begin
          if (t.patt_alarm)
            early_stop = 1'b1;

          if (t.alarm_32)
            in_idle_gap = 1'b0;
          else if (t.alarm_64)
            in_idle_gap = 1'b1;

          if (t.alarm_32 && (t.Patt_Recev || patt_detected)) begin
            nxt_state     = ST_PATTERN_DETECTED;
            patt_detected = 1'b1;
            timer_cnt     = 0;
            patt_cnt      = 0;
            in_idle_gap   = 1'b0;
            early_stop    = 1'b0;
          end
        end
      end

      ST_PATTERN_OFF: begin
        if (t.Patt_Recev || patt_detected) begin
          nxt_state     = ST_PATTERN_DETECTED;
          patt_detected = 1'b1;
          timer_cnt     = 0;
          patt_cnt      = 0;
          in_idle_gap   = 1'b0;
          early_stop    = 1'b0;
        end else if (t.alarm_1ms) begin
          in_idle_gap = 1'b0;
          early_stop  = 1'b0;
          if (timer_cnt == TIMER_CYCLES - 1) begin
            timer_cnt         = 0;
            post_timeout_flag = 1'b1;
            nxt_state         = ST_IDLE;
          end else begin
            timer_cnt = timer_cnt + 1;
            nxt_state = ST_PATTERN_OPERATIONAL;
          end
        end
      end

      ST_PATTERN_DETECTED: begin
        if (t.Patt_Recev)
          patt_detected = 1'b1;

        if (t.alarm_32)
          in_idle_gap = 1'b0;
        else if (t.alarm_64)
          in_idle_gap = 1'b1;

        if (t.alarm_32) begin
          if (patt_cnt == PATTERN_CYCLES - 1) begin
            nxt_state = ST_IDLE;
            patt_cnt  = 0;
            patt_done = 1'b1;
          end else begin
            patt_cnt  = patt_cnt + 1;
          end
        end
      end

      ST_SERIALIZE: begin
        if (t.alarm_32) begin
          nxt_state     = ST_IDLE;
          in_idle_gap   = 1'b0;
          frame_is_fifo = 1'b0;
          latched_dm    = 1'b0;
        end else if (t.alarm_64) begin
          in_idle_gap = 1'b1;
        end
      end

      default: nxt_state = ST_IDLE;
    endcase

    if (t.OPCODE != OPCODE_SBINIT) begin
      patt_done     = 1'b0;
      patt_detected = 1'b0;
      timer_cnt     = 0;
    end

    cur_state         = nxt_state;
    prev_send_pattern = t.Send_Pattern;
    prev_opcode       = t.OPCODE;
  endfunction : write

endclass : fsm_sbtx_subscriber

`endif // FSM_SBTX_SUBSCRIBER_SVH
