`ifndef MBRX_TOP_SCOREBOARD_SVH
`define MBRX_TOP_SCOREBOARD_SVH

// Black-Box End-to-End Top-Level Scoreboard for MB_RX.
//   - Receives one accumulated mbrx_top_in_seq_item per completed test/chunk window
//     from mbrx_top_in_tlm_assembler, computes the exact expected LCLK output via the
//     black-box reference model, and pushes it onto exp_out_q (FIFO order: oldest
//     expected output sits at the top, exp_out_q[0], checked once per input sequence).
//   - Receives full-snapshot mbrx_top_out_seq_item from mbrx_top_out_tlm_assembler
//     whenever any LCLK output flag asserts, pops the top of exp_out_q, and compares
//     ALL 6 output flags plus qualified payloads (pl_data / faulty_lanes).
//   - Faulty-lanes polarity at MB_RX top level is the bitwise inverse of Per_Lane_MBRX:
//       1 = functional active lane, 0 = faulty or degraded/untested lane.
//   - Reset output behavior is checked via mbrx_top_sva.
class mbrx_top_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(mbrx_top_scoreboard)

  // TLM Analysis Exports & FIFOs
  uvm_analysis_export   #(mbrx_top_in_seq_item)  sb_top_in_aexport;
  uvm_tlm_analysis_fifo #(mbrx_top_in_seq_item)  sb_top_in_fifo;

  uvm_analysis_export   #(mbrx_top_out_seq_item) sb_top_out_aexport;
  uvm_tlm_analysis_fifo #(mbrx_top_out_seq_item) sb_top_out_fifo;

  // Expected output FIFO (top entry exp_out_q[0] matched once per input sequence)
  mbrx_top_out_seq_item exp_out_q  [$];
  string                exp_desc_q [$];

  // Persistent LFSR23 Reference Model State (matches All_Lanes_LFSR_MBRX)
  localparam int        LFSR_W          = 23;
  localparam bit [22:0] LFSR_TAP_POINTS = 23'h210124;
  localparam bit [22:0] LFSR_SEEDS [7:0] = '{
    23'h1bb807, // lane 7 / 15
    23'h0277ce, // lane 6 / 14
    23'h19cfc9, // lane 5 / 13
    23'h010F12, // lane 4 / 12
    23'h18C0DB, // lane 3 / 11
    23'h1EC760, // lane 2 / 10
    23'h0607BB, // lane 1 /  9
    23'h1DBFBC  // lane 0 /  8
  };

  bit [LFSR_W-1:0] lfsr_reg [NUM_LANES-1:0];
  LTSM_states      prev_lfsr_state = _RESET;

  // Statistics
  int unsigned total_checked;
  int unsigned pass_count;
  int unsigned error_count;

  function new(string name = "mbrx_top_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    seed_all_lfsrs();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_top_in_aexport  = new("sb_top_in_aexport",  this);
    sb_top_in_fifo     = new("sb_top_in_fifo",     this);
    sb_top_out_aexport = new("sb_top_out_aexport", this);
    sb_top_out_fifo    = new("sb_top_out_fifo",    this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_top_in_aexport.connect(sb_top_in_fifo.analysis_export);
    sb_top_out_aexport.connect(sb_top_out_fifo.analysis_export);
  endfunction

  // ===========================================================================
  // Reference Model Helpers (LFSR23, Active Lane Range)
  // ===========================================================================
  protected function void seed_all_lfsrs();
    for (int lane = 0; lane < NUM_LANES; lane++) begin
      lfsr_reg[lane] = LFSR_SEEDS[lane % 8];
    end
  endfunction

  // Returns current MSB output bit and advances LFSR23 by 1 cycle
  protected function bit step_lane_lfsr(input int lane);
    bit [LFSR_W-1:0] nxt;

    nxt[0] = lfsr_reg[lane][LFSR_W-1];
    for (int b = 1; b < LFSR_W; b++) begin
      nxt[b] = LFSR_TAP_POINTS[b] ? (lfsr_reg[lane][b-1] ^ nxt[0]) : lfsr_reg[lane][b-1];
    end
    lfsr_reg[lane] = nxt;
    return nxt[0];
  endfunction

  protected function bit is_lane_active(
    input int                             lane,
    input logic [WIDTH_DEGRADE_LENGTH-1:0] wd
  );
    case (wd)
      All_Lanes:       return 1'b1;
      Least_Sig_Lanes: return (lane < (NUM_LANES / 2));
      Most_Sig_Lanes:  return (lane >= (NUM_LANES / 2));
      default:         return 1'b0;
    endcase
  endfunction

  // ===========================================================================
  // Black-Box Predictor (1 mbrx_top_in_seq_item -> 1 Expected mbrx_top_out_seq_item)
  // ===========================================================================
  protected function mbrx_top_out_seq_item predict_expected(mbrx_top_in_seq_item in_item);
    mbrx_top_out_seq_item exp = mbrx_top_out_seq_item::type_id::create("exp_out_item");

    // Re-seed LFSR23 model on reset or LTSM state change (matches LFSR_PerLane_MBRX)
    if (in_item.after_reset || (in_item.Opcode_Sync != prev_lfsr_state)) begin
      seed_all_lfsrs();
      prev_lfsr_state = in_item.Opcode_Sync;
    end

    case (in_item.op_type)

      // -----------------------------------------------------------------------
      // 1. _MBINIT_REPAIRVAL (128 frames x 8 UI): 16 consecutive clean frames
      // -----------------------------------------------------------------------
      OP_VALID_REPAIRVAL: begin
        int unsigned cons_cnt = 0;
        for (int f = 0; f < Total_Iterations; f++) begin
          bit frame_err = 1'b0;
          for (int b = 0; b < 8; b++) begin
            if (in_item.rvld_stream[f*8 + b] !== Valid_Frame[b])
              frame_err = 1'b1;
          end
          if (cons_cnt < Cons_Iterations) begin
            if (frame_err) cons_cnt = 0;
            else           cons_cnt++;
          end
        end
        exp.detec_succ        = (cons_cnt == Cons_Iterations);
        exp.valid_frame_error = !exp.detec_succ;
      end

      // -----------------------------------------------------------------------
      // 2. _MBTRAIN_VAL* (128 frames x 8 UI): total_errors <= eff_error_threshold
      // -----------------------------------------------------------------------
      OP_VALID_MBTRAIN: begin
        int unsigned total_errors = 0;
        for (int f = 0; f < Total_Iterations; f++) begin
          for (int b = 0; b < 8; b++) begin
            if (in_item.rvld_stream[f*8 + b] !== Valid_Frame[b])
              total_errors++;
          end
        end
        exp.detec_succ        = (total_errors <= in_item.eff_error_threshold);
        exp.valid_frame_error = !exp.detec_succ;
      end

      // -----------------------------------------------------------------------
      // 3. Per-Lane ID Test (128 iter x 16 bits): 16 consecutive clean ID frames
      //    Top-level faulty_lanes is INVERTED vs Per_Lane_MBRX:
      //      1 = functional active lane, 0 = faulty or degraded/untested lane.
      // -----------------------------------------------------------------------
      OP_LANE_ID_TEST: begin
        exp.Comparison_Done = 1'b1;
        exp.faulty_lanes    = '0; // default 0 (untested/degraded lanes = 0 at top level)

        for (int s = 0; s < NUM_LANES; s++) begin
          if (is_lane_active(s, in_item.eff_width_degrade)) begin
            logic [15:0] lane_id  = {4'b1010, s[7:0], 4'b1010};
            int unsigned cons_cnt = 0;

            for (int iter = 0; iter < Iteration_Count_Lane_ID; iter++) begin
              bit id_err = 1'b0;
              for (int p = 0; p < Pattern_Length; p++) begin
                if (in_item.rd_stream[iter*Pattern_Length + p][s] !== lane_id[p])
                  id_err = 1'b1;
              end
              if (cons_cnt < Suff_Frames) begin
                if (id_err) cons_cnt = 0;
                else        cons_cnt++;
              end
            end
            // Opposite of Per_Lane_MBRX: 1 = pass (functional), 0 = fail (faulty)
            exp.faulty_lanes[s] = (cons_cnt == Suff_Frames) ? 1'b1 : 1'b0;
          end
        end
      end

      // -----------------------------------------------------------------------
      // 4. 4K LFSR Pattern Test (4096 cycles): per-lane err_cnt <= eff_error_threshold
      //    Top-level faulty_lanes is INVERTED vs Per_Lane_MBRX:
      //      1 = functional active lane, 0 = faulty or degraded/untested lane.
      // -----------------------------------------------------------------------
      OP_LFSR_4K_TEST: begin
        int unsigned err_cnt [NUM_LANES-1:0];
        foreach (err_cnt[s]) err_cnt[s] = 0;

        for (int cyc = 0; cyc < LFSR_4K_TEST_CYCLES; cyc++) begin
          for (int s = 0; s < NUM_LANES; s++) begin
            bit lfsr_bit = step_lane_lfsr(s); // All 16 LFSRs step when Descr_EN == 1
            if (is_lane_active(s, in_item.eff_width_degrade)) begin
              if (in_item.rd_stream[cyc][s] !== lfsr_bit)
                err_cnt[s]++;
            end
          end
        end

        exp.Comparison_Done = 1'b1;
        exp.faulty_lanes    = '0; // untested/degraded lanes = 0 at top level
        for (int s = 0; s < NUM_LANES; s++) begin
          if (is_lane_active(s, in_item.eff_width_degrade)) begin
            // Opposite of Per_Lane_MBRX: 1 = pass (functional), 0 = fail (faulty)
            exp.faulty_lanes[s] = (err_cnt[s] <= in_item.eff_error_threshold) ? 1'b1 : 1'b0;
          end
        end
      end

      // -----------------------------------------------------------------------
      // 5. _ACTIVE Payload Chunk (32 cycles All_Lanes / 64 cycles Degraded)
      //    Descramble -> Deserialize (LSB-first per 8 UI) -> Pack into 64B pl_data
      // -----------------------------------------------------------------------
      OP_ACTIVE_ALL_LANES,
      OP_ACTIVE_LS_LANES,
      OP_ACTIVE_MS_LANES: begin
        int unsigned num_frames = in_item.num_cycles / 8;
        bit          chunk_err  = 1'b0;
        logic [7:0]  lane_byte [NUM_LANES-1:0];

        exp.pl_valid = 1'b1;
        exp.pl_data  = '0;

        for (int f = 0; f < num_frames; f++) begin
          foreach (lane_byte[s]) lane_byte[s] = '0;

          for (int b = 0; b < 8; b++) begin
            int cyc = f * 8 + b;
            if (in_item.rvld_stream[cyc] !== Valid_Frame[b])
              chunk_err = 1'b1;

            for (int s = 0; s < NUM_LANES; s++) begin
              bit lfsr_bit = step_lane_lfsr(s);
              // deserializer_MBRX shifts MSB-in right -> cycle b lands in bit b
              lane_byte[s][b] = in_item.rd_stream[cyc][s] ^ lfsr_bit;
            end
          end

          // WR_Control_MBRX + fifo_mem_MBRX byte mapping into pl_data[63:0][7:0]
          case (in_item.op_type)
            OP_ACTIVE_ALL_LANES: begin
              for (int s = 0; s < NUM_LANES; s++)
                exp.pl_data[f * 16 + s] = lane_byte[s];
            end
            OP_ACTIVE_LS_LANES: begin
              for (int s = 0; s < (NUM_LANES / 2); s++)
                exp.pl_data[f * 8 + s] = lane_byte[s];
            end
            OP_ACTIVE_MS_LANES: begin
              for (int s = 0; s < (NUM_LANES / 2); s++)
                exp.pl_data[f * 8 + s] = lane_byte[s + (NUM_LANES / 2)];
            end
            default: ;
          endcase
        end

        exp.pl_error = chunk_err;
      end

      // -----------------------------------------------------------------------
      // 6. _ACTIVE Post-Chunk Idle Drain -> mb_rx_done
      // -----------------------------------------------------------------------
      OP_IDLE_DRAIN: begin
        exp.mb_rx_done = 1'b1;
      end

      default: begin
        `uvm_warning(get_type_name(),
          $sformatf("Unhandled op_type in predict_expected: %s", in_item.convert2string()))
      end
    endcase

    return exp;
  endfunction

  // ===========================================================================
  // Strict All-Flag + Qualified-Payload Comparison
  // ===========================================================================
  protected function void compare_outputs(
    input string                src_desc,
    input mbrx_top_out_seq_item exp,
    input mbrx_top_out_seq_item act
  );
    bit mismatch = 1'b0;

    total_checked++;

    // Always compare ALL 6 status/control flags (catches spurious flags in unrelated states)
    if ((exp.pl_valid          !== act.pl_valid)          ||
        (exp.pl_error          !== act.pl_error)          ||
        (exp.mb_rx_done        !== act.mb_rx_done)        ||
        (exp.valid_frame_error !== act.valid_frame_error) ||
        (exp.detec_succ        !== act.detec_succ)        ||
        (exp.Comparison_Done   !== act.Comparison_Done))
      mismatch = 1'b1;

    // Qualified payload checks
    if ((exp.pl_valid === 1'b1 || act.pl_valid === 1'b1) && (exp.pl_data !== act.pl_data))
      mismatch = 1'b1;

    if ((exp.Comparison_Done === 1'b1 || act.Comparison_Done === 1'b1) &&
        (exp.faulty_lanes !== act.faulty_lanes))
      mismatch = 1'b1;

    if (mismatch) begin
      error_count++;
      `uvm_error(get_type_name(),
        $sformatf("MISMATCH for %s\n  EXP: %s\n  ACT: %s",
                  src_desc, exp.convert2string(), act.convert2string()))
    end else begin
      pass_count++;
      `uvm_info(get_type_name(),
        $sformatf("PASS for %s -> %s", src_desc, act.convert2string()),
        UVM_HIGH)
    end
  endfunction

  // ===========================================================================
  // Run Phase: Predict Expected Outputs into Top of Queue & Check Actual Outputs
  // ===========================================================================
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    fork
      // Producer: 1 input window -> 1 expected output pushed to exp_out_q
      forever begin
        mbrx_top_in_seq_item  in_item;
        mbrx_top_out_seq_item exp_item;
        sb_top_in_fifo.get(in_item);
        exp_item = predict_expected(in_item);
        exp_out_q.push_back(exp_item);
        exp_desc_q.push_back(in_item.convert2string());
      end

      // Consumer: compare each asserted LCLK output against top of exp_out_q (pop_front)
      forever begin
        mbrx_top_out_seq_item act_item;
        mbrx_top_out_seq_item exp_item;
        string                src_desc;
        sb_top_out_fifo.get(act_item);

        if (exp_out_q.size() == 0) begin
          error_count++;
          `uvm_error(get_type_name(),
            $sformatf("UNEXPECTED OUTPUT (no pending expected transaction): %s",
                      act_item.convert2string()))
        end else begin
          exp_item = exp_out_q.pop_front();
          src_desc = exp_desc_q.pop_front();
          compare_outputs(src_desc, exp_item, act_item);
        end
      end
    join_none
  endtask

  // ===========================================================================
  // Drain Helper: Wait Until All Expected Outputs Have Been Matched (with Timeout)
  // ===========================================================================
  virtual task wait_for_drain(input time timeout = 10us);
    fork
      begin
        wait (exp_out_q.size() == 0);
      end
      begin
        #(timeout);
        if (exp_out_q.size() > 0) begin
          `uvm_error(get_type_name(),
            $sformatf("wait_for_drain timed out after %0t with %0d pending expected outputs",
                      timeout, exp_out_q.size()))
        end
      end
    join_any
    disable fork;
  endtask

  // ===========================================================================
  // Check Phase: Ensure No Expected Outputs Were Dropped / Missing
  // ===========================================================================
  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    while (exp_out_q.size() > 0) begin
      mbrx_top_out_seq_item exp_item = exp_out_q.pop_front();
      string                src_desc = exp_desc_q.pop_front();
      error_count++;
      `uvm_error(get_type_name(),
        $sformatf("MISSING EXPECTED OUTPUT for %s\n  EXP: %s",
                  src_desc, exp_item.convert2string()))
    end
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info(get_type_name(),
      $sformatf("MB_RX Top Scoreboard Summary: CHECKED=%0d PASS=%0d ERROR=%0d",
                total_checked, pass_count, error_count),
      UVM_LOW)
  endfunction
endclass

`endif // MBRX_TOP_SCOREBOARD_SVH
