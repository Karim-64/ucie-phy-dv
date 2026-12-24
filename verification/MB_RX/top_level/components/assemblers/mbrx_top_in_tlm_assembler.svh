`ifndef MBRX_TOP_IN_TLM_ASSEMBLER_SVH
`define MBRX_TOP_IN_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_tin_en_seqr) //enable generator
`uvm_analysis_imp_decl(_tin_pl_seqr) //per lane
`uvm_analysis_imp_decl(_tin_et_seqr) //error threshold

// Pure Black-Box Top-Level INPUT Assembler:
//   - Subscribes ONLY to the 3 active top-level sequencers (no internal RTL signals).
//   - Deadlock-free & fork-order-safe: non-blocking write_* callbacks cache latest
//     driven pin values and schedule a single coalesced NBA event (->> mb_ev) per
//     MBCLK edge so run_phase() processes each cycle once after all Active writes finish.
//   - Tracks black-box effective configuration from top-level inputs alone:
//       * shadow_width_degrade   : defaults to All_Lanes after reset; updates only on
//                                  Width_Degrade_Update_Sync while idle (ignored mid-test).
//       * shadow_error_threshold : defaults to '0 after reset; latches latest LCLK
//                                  Error_Threshold on Test_Resp_mb_Sync while idle
//                                  (ignored mid-test).
//   - Accumulates RVLD_P and RD_P[15:0] for the exact parameter length of each test/mode
//     and emits one mbrx_top_in_seq_item upon window completion (plus OP_IDLE_DRAIN after
//     ACTIVE_IDLE_DRAIN_CYCLES idle cycles following an _ACTIVE chunk).
//   - Drops any in-progress sequence item on reset (reset is verified via SVA).
class mbrx_top_in_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_top_in_tlm_assembler)

  // TLM Analysis Imps (from the 3 active top-level sequencers)
  uvm_analysis_imp_tin_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_top_in_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_tin_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_top_in_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_tin_et_seqr #(mbrx_top_err_thresh_seq_item,        mbrx_top_in_tlm_assembler) et_seqr_imp;

  // Broadcast port to mbrx_top_scoreboard & mbrx_top_coverage
  uvm_analysis_port #(mbrx_top_in_seq_item) top_in_aport;

  // ---- Latest Cached Pin-Level Inputs (mirrors drv_cb pin hold behavior) ----
  logic                                             lat_rst_n              = 1'b0;
  LTSM_states                        lat_ltsm_state         = _RESET;
  logic                                             lat_rvld_p             = 1'b0;
  logic                                             lat_test_resp          = 1'b0;

  logic [NUM_LANES-1:0]              lat_rd_p               = '0;
  logic [WIDTH_DEGRADE_LENGTH-1:0]   lat_width_degrade      = All_Lanes;
  logic                                             lat_width_upd          = 1'b0;

  logic [ERROR_THRESHOLD_LENGTH-1:0] latest_lclk_err_thresh = '0;

  // ---- Coalesced NBA Event Barrier (eliminates Active-region fork ordering races) ----
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

  // ---- Black-Box Shadow Configuration & Multi-Cycle Accumulation State ----
  logic [WIDTH_DEGRADE_LENGTH-1:0]   shadow_width_degrade   = All_Lanes;
  logic [ERROR_THRESHOLD_LENGTH-1:0] shadow_error_threshold = '0;

  bit                  valid_delay          = 1'b0;
  bit                  test_resp_armed      = 1'b0;
  bit                  in_progress          = 1'b0;
  int unsigned         cycle_cnt            = 0;
  int unsigned         target_cycles        = 0;
  mbrx_top_in_seq_item cur_item             = null;

  // _ACTIVE post-chunk idle drain tracking (for OP_IDLE_DRAIN / mb_rx_done)
  bit                  active_drain_pending  = 1'b0;
  int unsigned         active_idle_cnt       = 0;
  bit                  reset_since_last_emit = 1'b1;

  function new(string name = "mbrx_top_in_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp  = new("en_seqr_imp",  this);
    pl_seqr_imp  = new("pl_seqr_imp",  this);
    et_seqr_imp  = new("et_seqr_imp",  this);
    top_in_aport = new("top_in_aport", this);
  endfunction

  // ===========================================================================
  // Non-Blocking Analysis Write Callbacks
  // ===========================================================================
  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_tin_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    lat_rst_n      = t.RST_n;
    lat_ltsm_state = LTSM_states'(t.LTSM_State);
    lat_rvld_p     = t.Valid;
    lat_test_resp  = t.Test_Resp;
    schedule_mb_step();
  endfunction

  virtual function void write_tin_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    lat_rd_p          = t.Compare_ip;
    lat_width_degrade = t.Width_Degrade;
    lat_width_upd     = t.Width_Degrade_Update;
    schedule_mb_step();
  endfunction

  virtual function void write_tin_et_seqr(mbrx_top_err_thresh_seq_item t);
    if (t == null) return;
    // Sporadic LCLK update: cache only, never triggers an MBCLK step
    latest_lclk_err_thresh = t.Error_Threshold;
  endfunction

  // ===========================================================================
  // Helper Functions: Reset Drop & State/Width Classification
  // ===========================================================================
  protected function void reset_state();
    cur_item               = null;
    in_progress            = 1'b0;
    cycle_cnt              = 0;
    target_cycles          = 0;
    valid_delay            = 1'b0;
    test_resp_armed        = 1'b0;
    active_drain_pending   = 1'b0;
    active_idle_cnt        = 0;
    shadow_width_degrade   = All_Lanes;
    shadow_error_threshold = '0;
    reset_since_last_emit  = 1'b1;
  endfunction

  protected function void drop_in_progress();
    cur_item      = null;
    in_progress   = 1'b0;
    cycle_cnt     = 0;
    target_cycles = 0;
  endfunction

  // Classify functionality and exact cycle length from LTSM_State & shadow_width_degrade.
  // Returns 1 if the state/width pair corresponds to a valid MB_RX operation, else 0.
  protected function bit classify_operation(
    input  LTSM_states                      st,
    input  logic [WIDTH_DEGRADE_LENGTH-1:0] wd,
    output mbrx_op_e                                       op,
    output int unsigned                                    len,
    output bit                                             needs_test_resp
  );
    op              = OP_NONE;
    len             = 0;
    needs_test_resp = 1'b0;

    case (st)
      _ACTIVE: begin
        needs_test_resp = 1'b0;
        case (wd)
          All_Lanes: begin
            op  = OP_ACTIVE_ALL_LANES;
            len = ACTIVE_ALL_LANES_CYCLES;
            return 1'b1;
          end
          Least_Sig_Lanes: begin
            op  = OP_ACTIVE_LS_LANES;
            len = ACTIVE_DEGRADED_LANES_CYCLES;
            return 1'b1;
          end
          Most_Sig_Lanes: begin
            op  = OP_ACTIVE_MS_LANES;
            len = ACTIVE_DEGRADED_LANES_CYCLES;
            return 1'b1;
          end
          default: return 1'b0; // Illegal width inhibits _ACTIVE
        endcase
      end

      _MBINIT_REPAIRVAL: begin
        op              = OP_VALID_REPAIRVAL;
        len             = VALID_TRAIN_CYCLES;
        needs_test_resp = 1'b1;
        return 1'b1;
      end

      _MBTRAIN_VALVREF,
      _MBTRAIN_VALTRAINCENTER,
      _MBTRAIN_VALTRAINVREF: begin
        op              = OP_VALID_MBTRAIN;
        len             = VALID_TRAIN_CYCLES;
        needs_test_resp = 1'b1;
        return 1'b1;
      end

      _MBINIT_REVERSALMB,
      _MBINIT_REPAIRMB: begin
        op              = OP_LANE_ID_TEST;
        len             = LANE_ID_TEST_CYCLES;
        needs_test_resp = 1'b1;
        return 1'b1;
      end

      _MBTRAIN_DATAVREF,
      _MBTRAIN_DATATRAINCENTER1,
      _MBTRAIN_DATATRAINVREF,
      _MBTRAIN_RXDESKEW,
      _MBTRAIN_DATATRAINCENTER2,
      _MBTRAIN_LINKSPEED: begin
        op              = OP_LFSR_4K_TEST;
        len             = LFSR_4K_TEST_CYCLES;
        needs_test_resp = 1'b1;
        return 1'b1;
      end

      default: return 1'b0;
    endcase
  endfunction

  // ===========================================================================
  // Single MBCLK Processing Step
  // ===========================================================================
  protected function void step_mb_cycle();
    bit          valid_detected;
    mbrx_op_e    cand_op;
    int unsigned cand_len;
    bit          cand_needs_tr;
    bit          is_valid_op;

    // 1. Hardware Reset or _RESET state: drop in-progress item & restore defaults
    //    (reset pin behavior is verified by mbrx_top_sva)
    if ((lat_rst_n !== 1'b1) || (lat_ltsm_state == _RESET)) begin
      reset_state();
      return;
    end

    // Rising-edge detector matching Enable_Generator_MBRX.Valid_Detected
    valid_detected = (!valid_delay) && (lat_rvld_p === 1'b1);

    // 2. Abort / drop in-progress window if LTSM_State changed mid-test
    if (in_progress && (lat_ltsm_state != cur_item.Opcode_Sync)) begin
      `uvm_info(get_type_name(),
        $sformatf("Dropping interrupted %s window (%0d/%0d cycles) due to state change %s -> %s",
                  cur_item.op_type.name(), cycle_cnt, target_cycles,
                  cur_item.Opcode_Sync.name(), lat_ltsm_state.name()),
        UVM_MEDIUM)
      drop_in_progress();
      test_resp_armed      = 1'b0;
      active_drain_pending = 1'b0;
      active_idle_cnt      = 0;
    end

    // 3. When IDLE (!in_progress): start a new window on valid_detected if armed/eligible
    if (!in_progress) begin
      is_valid_op = classify_operation(lat_ltsm_state, shadow_width_degrade,
                                       cand_op, cand_len, cand_needs_tr);

      if (is_valid_op && valid_detected && (!cand_needs_tr || test_resp_armed)) begin
        cur_item                     = mbrx_top_in_seq_item::type_id::create("top_in_item");
        cur_item.op_type             = cand_op;
        cur_item.Opcode_Sync         = lat_ltsm_state;
        cur_item.eff_width_degrade   = shadow_width_degrade;
        cur_item.eff_error_threshold = shadow_error_threshold;
        cur_item.num_cycles          = cand_len;
        cur_item.after_reset         = reset_since_last_emit;
        reset_since_last_emit        = 1'b0;

        in_progress                  = 1'b1;
        cycle_cnt                    = 0;
        target_cycles                = cand_len;

        // New _ACTIVE chunk cancels pending idle drain timer
        active_drain_pending         = 1'b0;
        active_idle_cnt              = 0;
      end
    end

    // 4. Accumulate current cycle into in-progress transaction
    //    (Note: mid-test width_degrade / error_threshold changes are intentionally ignored)
    if (in_progress) begin
      cur_item.rvld_stream.push_back(lat_rvld_p);
      cur_item.rd_stream.push_back(lat_rd_p);
      cycle_cnt++;

      if (cycle_cnt == target_cycles) begin
        mbrx_top_in_seq_item emit_item = cur_item;
        bit was_active = (emit_item.Opcode_Sync == _ACTIVE);

        top_in_aport.write(emit_item);
        drop_in_progress();

        if (was_active) begin
          // Arm post-chunk idle drain tracker for OP_IDLE_DRAIN (mb_rx_done)
          active_drain_pending = 1'b1;
          active_idle_cnt      = 0;
        end else begin
          // Bring-Up test completed: disarm until next Test_Resp_mb_Sync handshake
          test_resp_armed      = 1'b0;
        end
      end
    end else begin
      // 5. Idle-cycle processing (not mid-test):
      //    a) Track _ACTIVE idle drain for OP_IDLE_DRAIN (mb_rx_done after 3 idle cycles)
      if (active_drain_pending) begin
        if (lat_ltsm_state == _ACTIVE) begin
          active_idle_cnt++;
          if (active_idle_cnt == ACTIVE_IDLE_DRAIN_CYCLES) begin
            mbrx_top_in_seq_item drain_item = mbrx_top_in_seq_item::type_id::create("top_in_drain_item");
            drain_item.op_type             = OP_IDLE_DRAIN;
            drain_item.Opcode_Sync         = _ACTIVE;
            drain_item.eff_width_degrade   = shadow_width_degrade;
            drain_item.eff_error_threshold = shadow_error_threshold;
            drain_item.num_cycles          = ACTIVE_IDLE_DRAIN_CYCLES;
            top_in_aport.write(drain_item);
            active_drain_pending = 1'b0;
            active_idle_cnt      = 0;
          end
        end else begin
          active_drain_pending = 1'b0;
          active_idle_cnt      = 0;
        end
      end

      //    b) Update black-box shadow configuration ONLY while idle (registered effect on next cycle)
      if (lat_width_upd === 1'b1) begin
        shadow_width_degrade = lat_width_degrade;
      end
      if (lat_test_resp === 1'b1) begin
        shadow_error_threshold = latest_lclk_err_thresh;
        test_resp_armed        = 1'b1;
      end
    end

    // 6. Update Valid_Delay for next MBCLK edge's rising-edge detector
    valid_delay = (lat_rvld_p === 1'b1);
  endfunction

  // ===========================================================================
  // Run Phase: Wakes Once Per Active MBCLK Edge via Coalesced NBA Event
  // ===========================================================================
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(mb_ev);
      mb_ev_pending = 1'b0;
      step_mb_cycle();
    end
  endtask
endclass

`endif // MBRX_TOP_IN_TLM_ASSEMBLER_SVH
