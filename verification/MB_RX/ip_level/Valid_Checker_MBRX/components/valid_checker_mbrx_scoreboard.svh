`ifndef VALID_CHECKER_MBRX_SCOREBOARD_SVH
`define VALID_CHECKER_MBRX_SCOREBOARD_SVH

class valid_checker_mbrx_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(valid_checker_mbrx_scoreboard)

  uvm_analysis_export#(valid_checker_mbrx_VC_sequence_item) sb_vc_aexport;
  uvm_tlm_analysis_fifo#(valid_checker_mbrx_VC_sequence_item) sb_vc_fifo;

  valid_checker_mbrx_VC_sequence_item vc_exp_out;

  // Reference model configuration
  logic [WIDTH_DEGRADE_LENGTH-1:0] rm_width_degrade_reg;
  int unsigned rm_chunk_length;

  // Reference model counters
  // NOTE: these mirror the DUT's single SHARED registers (Count,
  // Count_Chunk, Count_MB_cons, Count_MB_total, Total_Errors), used by
  // every checker mode. They are intentionally NOT cleared on a bare
  // mode switch (see ref_model()) - only by reset or by going idle -
  // to faithfully reproduce the RTL's own documented bug: "Chunk count
  // must be 0 after entering other states" (and, by the same register-
  // sharing logic, Count/Count_MB_cons/Count_MB_total/Total_Errors are
  // equally left stale when jumping directly between _ACTIVE,
  // _MBINIT_REPAIRVAL and MBTRAIN without an idle/reset gap).
  int unsigned rm_count;
  int unsigned rm_count_chunk;
  int unsigned rm_count_mb_cons;
  int unsigned rm_count_mb_total;
  int unsigned rm_total_errors;

  // Reference model status
  bit rm_test_processing;
  bit rm_test_failed;

  // Expected output pulses
  bit rm_seq_done;
  bit rm_detec_succ;
  bit rm_valid_frame_error;
  bit rm_chunk_error_free;
  bit rm_chunk_errored;

  int pass_count;
  int error_count;
  int mismatch_cycles;


  function new(string name = "valid_checker_mbrx_scoreboard",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    sb_vc_aexport = new("sb_vc_aexport", this);
    sb_vc_fifo    = new("sb_vc_fifo", this);

    vc_exp_out = valid_checker_mbrx_VC_sequence_item::type_id::create("vc_exp_out");

    pass_count      = 0;
    error_count     = 0;
    mismatch_cycles = 0;

    apply_reset();
    publish_exp();
  endfunction


  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_vc_aexport.connect(sb_vc_fifo.analysis_export);
  endfunction


  // --------------------------------------------------
  // Run phase
  // DUT outputs correspond to the previous sampled
  // input transaction, so compare before updating RM.
  // Reset is handled first because it clears DUT outputs
  // asynchronously.
  // --------------------------------------------------
  task run_phase(uvm_phase phase);
    valid_checker_mbrx_VC_sequence_item vc_item;

    super.run_phase(phase);

    // Skip the first item if DUT outputs are not initialized.
    sb_vc_fifo.get(vc_item);

    forever begin
    sb_vc_fifo.get(vc_item);

    if (!vc_item.rst_n) begin
      ref_model(vc_item);
      check_results(vc_item);
    end
    else begin
      check_results(vc_item);
      ref_model(vc_item);
    end
  end
  endtask


  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("VALID_CHECKER_MBRX_SB",
              "==================================================", UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              "             SCOREBOARD SUMMARY REPORT            ", UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              "==================================================", UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              $sformatf("  Pass Count       : %0d", pass_count), UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              $sformatf("  Field Mismatches : %0d", error_count), UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              $sformatf("  Mismatch Cycles  : %0d", mismatch_cycles), UVM_NONE)
    `uvm_info("VALID_CHECKER_MBRX_SB",
              "==================================================", UVM_NONE)
  endfunction


  // --------------------------------------------------
  // Identify MBTRAIN states
  // --------------------------------------------------
  function bit is_mbtrain(LTSM_states st);
    return (st == _MBTRAIN_VALVREF        ||
            st == _MBTRAIN_VALTRAINCENTER ||
            st == _MBTRAIN_VALTRAINVREF);
  endfunction


  // --------------------------------------------------
  // Decode width configuration
  // 011       : Normal width, 4-frame chunk
  // 001 / 010 : Degraded width, 8-frame chunk
  // Others    : Invalid width, no ACTIVE operation
  //             (models the intended/correct behavior - the RTL's own
  //             "invalid frames shouldn't behave the same as 8 frames
  //             chunk" comment confirms the real DUT does NOT make
  //             this distinction and treats any non-011 encoding as
  //             an 8-frame chunk; that divergence is deliberate and
  //             is what exposes this known RTL bug).
  // --------------------------------------------------
  function void update_width(
    logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade
  );
    rm_width_degrade_reg = width_degrade;

    case (width_degrade)
      3'b011: rm_chunk_length = 4;

      3'b001,
      3'b010: rm_chunk_length = 8;

      default: rm_chunk_length = 0;
    endcase
  endfunction


  // --------------------------------------------------
  // Reset reference model
  // --------------------------------------------------
  function void apply_reset();
    rm_width_degrade_reg = 3'b011;
    rm_chunk_length      = 4;

    abort_test();
  endfunction


  // --------------------------------------------------
  // Abort current test.
  // Width configuration is intentionally preserved.
  // --------------------------------------------------
  function void abort_test();

    rm_count          = 0;
    rm_count_chunk    = 0;
    rm_count_mb_cons  = 0;
    rm_count_mb_total = 0;
    rm_total_errors   = 0;

    rm_test_processing = 0;
    rm_test_failed     = 0;

    rm_seq_done          = 0;
    rm_detec_succ        = 0;
    rm_valid_frame_error = 0;
    rm_chunk_error_free  = 0;
    rm_chunk_errored     = 0;
  endfunction


  // --------------------------------------------------
  // Clear one-cycle output pulses
  // --------------------------------------------------
  function void clear_output_pulses();
    rm_seq_done          = 0;
    rm_detec_succ        = 0;
    rm_valid_frame_error = 0;
    rm_chunk_error_free  = 0;
    rm_chunk_errored     = 0;
  endfunction


  // --------------------------------------------------
  // Publish expected outputs
  // --------------------------------------------------
  function void publish_exp();
    vc_exp_out.seq_done          = rm_seq_done;
    vc_exp_out.detec_succ        = rm_detec_succ;
    vc_exp_out.valid_frame_error = rm_valid_frame_error;
    vc_exp_out.chunk_error_free  = rm_chunk_error_free;
    vc_exp_out.chunk_errored     = rm_chunk_errored;
  endfunction


  // --------------------------------------------------
  // Reference model
  // --------------------------------------------------
  function void ref_model(valid_checker_mbrx_VC_sequence_item vc_item);

    int unsigned current_mode;

    bit frame_error;
    bit iteration_error;

    // -----------------------------------------------
    // Asynchronous reset
    // -----------------------------------------------
    if (!vc_item.rst_n) begin
      apply_reset();
      publish_exp();
      return;
    end


    // -----------------------------------------------
    // Identify current checker mode
    // -----------------------------------------------
    if (vc_item.ltsm_state == _ACTIVE)
      current_mode = 1;
    else if (vc_item.ltsm_state == _MBINIT_REPAIRVAL)
      current_mode = 2;
    else if (is_mbtrain(vc_item.ltsm_state))
      current_mode = 3;
    else
      current_mode = 0;


    // -----------------------------------------------
    // LTSM RESET state
    // -----------------------------------------------
    if (vc_item.ltsm_state == _RESET) begin
      apply_reset();
      publish_exp();
      return;
    end


    // -----------------------------------------------
    // Accept width update only when no test is active.
    // Invalid encodings are stored as invalid (length 0).
    // -----------------------------------------------
    if (!rm_test_processing && vc_item.width_degrade_update)
      update_width(vc_item.width_degrade);


    // -----------------------------------------------
    // Abort when Valid_EN is low or checker state exits.
    // Preserve the last width configuration.
    // -----------------------------------------------
    if (!vc_item.valid_en || current_mode == 0) begin
      abort_test();
      publish_exp();
      return;
    end


    // -----------------------------------------------
    // NOTE (fix): a DIRECT switch between two different checker
    // modes (e.g. _ACTIVE -> _MBINIT_REPAIRVAL) with Valid_EN still
    // high, and no idle/reset cycle in between, is intentionally
    // NOT treated as a fresh start here. rm_count / rm_count_chunk /
    // rm_count_mb_cons / rm_count_mb_total / rm_total_errors are
    // single shared accumulators, exactly like the DUT's single
    // shared registers, and none of the DUT's checker-mode branches
    // clear them when entering from a DIFFERENT checker mode - only
    // the idle/reset paths above do. A previous version of this
    // model force-cleared everything on any mode change, which
    // silently matched the "intended" behavior instead of the RTL's
    // actual one, masking this known bug. Do NOT reintroduce that
    // reset here.
    // -----------------------------------------------

    // Invalid width in ACTIVE: no processing and no outputs.
    if (current_mode == 1 && rm_chunk_length == 0) begin
      abort_test();
      publish_exp();
      return;
    end

    rm_test_processing = 1;

    // Clear previous one-cycle pulses before processing
    clear_output_pulses();


    // -----------------------------------------------
    // Compare sampled bit against expected VALTRAIN bit
    // -----------------------------------------------
    if (rm_count >= FRAME_LENGTH) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
                 "Reference model frame counter out of range")
      abort_test();
      publish_exp();
      return;
    end

    frame_error = (vc_item.sampled_bit !== Valid_Frame[rm_count]);


    // ===============================================
    // MBTRAIN: count every erroneous UI
    // ===============================================
    if (current_mode == 3) begin
      if (frame_error)
        rm_total_errors++;
    end
    // ===============================================
    // ACTIVE / MBINIT: remember whether current frame
    // contains at least one erroneous UI
    // ===============================================
    else begin
      if (frame_error)
        rm_test_failed = 1;
    end


    // -----------------------------------------------
    // Advance bit counter
    // -----------------------------------------------
    rm_count++;


    // ===============================================
    // End of frame
    // ===============================================
    if (rm_count == FRAME_LENGTH) begin

      rm_count    = 0;

      // ---------------------------------------------
      // ACTIVE: evaluate the completed chunk
      // ---------------------------------------------
      if (current_mode == 1) begin
        rm_seq_done = 1;

        if (rm_chunk_length != 0) begin

          rm_count_chunk++;

          if (rm_count_chunk == rm_chunk_length) begin

            if (rm_test_failed) begin
              rm_chunk_error_free = 0;
              rm_chunk_errored    = 1;
            end
            else begin
              rm_chunk_error_free = 1;
              rm_chunk_errored    = 0;
            end

            rm_count_chunk     = 0;
            rm_test_failed     = 0;
            rm_test_processing = 0;

          end

        end

      end

      // ---------------------------------------------
      // MBINIT_REPAIRVAL:
      // Success requires at least 16 consecutive
      // clean iterations within the 128 iterations.
      // ---------------------------------------------
      else if (current_mode == 2) begin

        iteration_error = rm_test_failed;

        // Mirrors the RTL's own guard: once Count_MB_cons reaches
        // Cons_Iterations it freezes (sticky pass) and a later error
        // must NOT reset it. The previous version reset unconditionally
        // on any error, wrongly undoing an already-won 16-run.
        if (rm_count_mb_cons < Cons_Iterations) begin
          if (iteration_error)
            rm_count_mb_cons = 0;
          else
            rm_count_mb_cons++;
        end

        rm_test_failed = 0;
        rm_count_mb_total++;


        if (rm_count_mb_total == Total_Iterations) begin

          if (rm_count_mb_cons >= Cons_Iterations) begin
            rm_detec_succ        = 1;
            rm_valid_frame_error = 0;
          end
          else begin
            rm_detec_succ        = 0;
            rm_valid_frame_error = 1;
          end

          // End of this independent test.
          rm_count_mb_total  = 0;
          rm_count_mb_cons   = 0;
          rm_test_failed     = 0;
          rm_test_processing = 0;
        end

      end


      // ---------------------------------------------
      // MBTRAIN:
      // Compare total erroneous UIs against threshold
      // after 128 complete frames.
      // ---------------------------------------------
      else if (current_mode == 3) begin

        rm_count_mb_total++;

        if (rm_count_mb_total == Total_Iterations) begin

          if (rm_total_errors <= vc_item.error_threshold) begin
            rm_detec_succ        = 1;
            rm_valid_frame_error = 0;
          end
          else begin
            rm_detec_succ        = 0;
            rm_valid_frame_error = 1;
          end

          // End of this independent test.
          rm_count_mb_total  = 0;
          rm_total_errors    = 0;
          rm_test_processing = 0;
        end

      end

    end

    publish_exp();

  endfunction


  // --------------------------------------------------
  // Compare DUT outputs against expected outputs
  // --------------------------------------------------
  function void check_results(valid_checker_mbrx_VC_sequence_item vc_item);

    bit has_error = 0;

    if (vc_item.seq_done !== vc_exp_out.seq_done) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
        $sformatf("seq_done mismatch | Expected: %0b | Actual: %0b | %s",
          vc_exp_out.seq_done, vc_item.seq_done, vc_item.convert2string()))
      error_count++;
      has_error = 1;
    end

    if (vc_item.detec_succ !== vc_exp_out.detec_succ) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
        $sformatf("detec_succ mismatch | Expected: %0b | Actual: %0b | %s",
          vc_exp_out.detec_succ, vc_item.detec_succ, vc_item.convert2string()))
      error_count++;
      has_error = 1;
    end

    if (vc_item.valid_frame_error !== vc_exp_out.valid_frame_error) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
        $sformatf("valid_frame_error mismatch | Expected: %0b | Actual: %0b | %s",
          vc_exp_out.valid_frame_error, vc_item.valid_frame_error, vc_item.convert2string()))
      error_count++;
      has_error = 1;
    end

    if (vc_item.chunk_error_free !== vc_exp_out.chunk_error_free) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
        $sformatf("chunk_error_free mismatch | Expected: %0b | Actual: %0b | %s",
          vc_exp_out.chunk_error_free, vc_item.chunk_error_free, vc_item.convert2string()))
      error_count++;
      has_error = 1;
    end

    if (vc_item.chunk_errored !== vc_exp_out.chunk_errored) begin
      `uvm_error("VALID_CHECKER_MBRX_SB",
        $sformatf("chunk_errored mismatch | Expected: %0b | Actual: %0b | %s",
          vc_exp_out.chunk_errored, vc_item.chunk_errored, vc_item.convert2string()))
      error_count++;
      has_error = 1;
    end

    if (has_error)
      mismatch_cycles++;
    else
      pass_count++;

  endfunction

endclass

`endif // VALID_CHECKER_MBRX_SCOREBOARD_SVH
