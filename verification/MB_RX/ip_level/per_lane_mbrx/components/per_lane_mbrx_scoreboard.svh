`ifndef PER_LANE_MBRX_SCOREBOARD_SVH
`define PER_LANE_MBRX_SCOREBOARD_SVH

class per_lane_mbrx_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(per_lane_mbrx_scoreboard)
  uvm_analysis_export #(per_lane_mbrx_sequence_item)   sb_aexport;
  uvm_tlm_analysis_fifo #(per_lane_mbrx_sequence_item) sb_fifo;

  // Reference model state and expected outputs
  logic Comparison_Done_exp = 1'b0;
  logic [NUM_LANES-1:0] Faulty_Lanes_exp = '0;
  logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade_reg = All_Lanes;
  bit mid_process = 1'b0;

  // Counters and per-lane tracking
  int unsigned pattern_counter = 0;
  int unsigned iteration_counter = 0;
  int unsigned cons_counter [NUM_LANES];
  int unsigned error_bits_lfsr [NUM_LANES];
  bit [NUM_LANES-1:0] lane_id_flag = '0;

  // Scoreboard statistics
  int unsigned total_transactions = 0;
  int unsigned match_count = 0;
  int unsigned mismatch_count = 0;

  function new(string name = "per_lane_mbrx_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aexport = new("sb_aexport", this);
    sb_fifo    = new("sb_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aexport.connect(sb_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    per_lane_mbrx_sequence_item t;
    super.run_phase(phase);
    forever begin
      sb_fifo.get(t);
      check_item(t);
    end
  endtask

  function void check_item(per_lane_mbrx_sequence_item t);
    total_transactions++;

    if (t.Comparison_Done || Comparison_Done_exp) begin
      if ((t.Comparison_Done !== Comparison_Done_exp) || (t.Faulty_Lanes !== Faulty_Lanes_exp)) begin
        `uvm_error("SB_MISMATCH", $sformatf(
          "Mismatch at Transaction %0d!\n  Expected -> Comparison_Done: %0b, Faulty_Lanes: 0x%04h\n  Actual   -> Comparison_Done: %0b, Faulty_Lanes: 0x%04h",
          total_transactions, Comparison_Done_exp, Faulty_Lanes_exp, t.Comparison_Done, t.Faulty_Lanes))
        mismatch_count++;
      end else begin
        // `uvm_info("SB_MATCH", $sformatf(
        //   "Match at Transaction %0d! Comparison_Done: %0b, Faulty_Lanes: 0x%04h",
        //   total_transactions, t.Comparison_Done, t.Faulty_Lanes), UVM_LOW)
        match_count++;
      end
    end

    // Bug 1 check: LTSM_State == RESET must act as a full reset clearing internal variables and outputs
    if (!t.RST_n || (t.LTSM_State == RESET)) begin
      width_degrade_reg   = All_Lanes;
      Comparison_Done_exp = 1'b0;
      Faulty_Lanes_exp    = '0;
      mid_process         = 1'b0;
      pattern_counter     = 0;
      iteration_counter   = 0;
      lane_id_flag        = '0;
      for (int s = 0; s < NUM_LANES; s++) begin
        cons_counter[s]    = 0;
        error_bits_lfsr[s] = 0;
      end
    end else begin
      // Width degradation update (Width_Degrade_Update ignored mid-process)
      if (t.Width_Degrade_Update && !mid_process) begin
        width_degrade_reg = t.Width_Degrade;
      end

      if (t.Comparison_EN) begin
        Comparison_Done_exp = 1'b0;
        Faulty_Lanes_exp    = '0;
        mid_process         = 1'b1;

        if (t.Comparison_Type) begin
          // Mode 1: Per-Lane ID Test (128 iterations of 16-bit patterns = 2048 cycles)
          if (width_degrade_reg == Least_Sig_Lanes) begin
            for (int s = 0; s < NUM_LANES/2; s++) begin
              if (t.Compare_ip[s] != t.Lanes_IDs[s][pattern_counter])
                lane_id_flag[s] = 1'b1;
            end
          end else if (width_degrade_reg == Most_Sig_Lanes) begin
            for (int s = NUM_LANES/2; s < NUM_LANES; s++) begin
              if (t.Compare_ip[s] != t.Lanes_IDs[s][pattern_counter])
                lane_id_flag[s] = 1'b1;
            end
          end else if (width_degrade_reg == All_Lanes) begin
            for (int s = 0; s < NUM_LANES; s++) begin
              if (t.Compare_ip[s] != t.Lanes_IDs[s][pattern_counter])
                lane_id_flag[s] = 1'b1;
            end
          end

          if (pattern_counter == Pattern_Length - 1) begin
            pattern_counter = 0;

            if (width_degrade_reg == Least_Sig_Lanes) begin
              
              for (int s = 0; s < NUM_LANES/2; s++) begin
                if (cons_counter[s] < Suff_Frames) begin
                  if (lane_id_flag[s])
                    cons_counter[s] = 0;
                  else
                    cons_counter[s] = cons_counter[s] + 1;
                end
              end

            end else if (width_degrade_reg == Most_Sig_Lanes) begin
              for (int s = NUM_LANES/2; s < NUM_LANES; s++) begin
                if (cons_counter[s] < Suff_Frames) begin
                  if (lane_id_flag[s])
                    cons_counter[s] = 0;
                  else
                    cons_counter[s] = cons_counter[s] + 1;
                end
              end
            end else if (width_degrade_reg == All_Lanes) begin
              for (int s = 0; s < NUM_LANES; s++) begin
                if (cons_counter[s] < Suff_Frames) begin
                  if (lane_id_flag[s])
                    cons_counter[s] = 0;
                  else
                    cons_counter[s] = cons_counter[s] + 1;
                end
              end
            end

            lane_id_flag = '0;

            if (iteration_counter == Iteration_Count_Lane_ID - 1) begin
              iteration_counter   = 0;
              mid_process         = 1'b0;
              Comparison_Done_exp = 1'b1;

              if (width_degrade_reg == Least_Sig_Lanes) begin
                for (int s = 0; s < NUM_LANES/2; s++) begin
                  if (cons_counter[s] == Suff_Frames)
                    Faulty_Lanes_exp[s] = 1'b0;
                  else
                    Faulty_Lanes_exp[s] = 1'b1;
                end
                Faulty_Lanes_exp[NUM_LANES-1 : NUM_LANES/2] = 8'hFF;
              end else if (width_degrade_reg == Most_Sig_Lanes) begin
                for (int s = NUM_LANES/2; s < NUM_LANES; s++) begin
                  if (cons_counter[s] == Suff_Frames)
                    Faulty_Lanes_exp[s] = 1'b0;
                  else
                    Faulty_Lanes_exp[s] = 1'b1;
                end
                Faulty_Lanes_exp[(NUM_LANES/2)-1 : 0] = 8'hFF;
              end else if (width_degrade_reg == All_Lanes) begin
                for (int s = 0; s < NUM_LANES; s++) begin
                  if (cons_counter[s] == Suff_Frames)
                    Faulty_Lanes_exp[s] = 1'b0;
                  else
                    Faulty_Lanes_exp[s] = 1'b1;
                end
              end else begin
                // Bug 2 check: Unmapped Width_Degrade encodings should fail-safe to all faulty (16'hFFFF)
                Faulty_Lanes_exp = 16'hFFFF;
              end

              // Clear per-lane consecutive counters at end of test to support back-to-back tests
              for (int s = 0; s < NUM_LANES; s++) begin
                cons_counter[s] = 0;
              end
            end else begin
              iteration_counter = iteration_counter + 1;
            end
          end else begin
            pattern_counter = pattern_counter + 1;
          end

        end else begin
          // Mode 2: LFSR Pattern Test (4096 cycles)
          if (width_degrade_reg == Least_Sig_Lanes) begin
            for (int s = 0; s < NUM_LANES/2; s++) begin
              if (t.Compare_ip[s] != t.LFSR_Pattern[s])
                error_bits_lfsr[s] = error_bits_lfsr[s] + 1;
            end
          end else if (width_degrade_reg == Most_Sig_Lanes) begin
            for (int s = NUM_LANES/2; s < NUM_LANES; s++) begin
              if (t.Compare_ip[s] != t.LFSR_Pattern[s])
                error_bits_lfsr[s] = error_bits_lfsr[s] + 1;
            end
          end else if (width_degrade_reg == All_Lanes) begin
            for (int s = 0; s < NUM_LANES; s++) begin
              if (t.Compare_ip[s] != t.LFSR_Pattern[s])
                error_bits_lfsr[s] = error_bits_lfsr[s] + 1;
            end
          end

          if (iteration_counter == Iteration_Count_LFSR - 1) begin
            iteration_counter   = 0;
            mid_process         = 1'b0;
            Comparison_Done_exp = 1'b1;

            if (width_degrade_reg == Least_Sig_Lanes) begin
              for (int s = 0; s < NUM_LANES/2; s++) begin
                if (error_bits_lfsr[s] <= t.Error_Threshold)
                  Faulty_Lanes_exp[s] = 1'b0;
                else
                  Faulty_Lanes_exp[s] = 1'b1;
              end
              Faulty_Lanes_exp[NUM_LANES-1 : NUM_LANES/2] = 8'hFF;
            end else if (width_degrade_reg == Most_Sig_Lanes) begin
              for (int s = NUM_LANES/2; s < NUM_LANES; s++) begin
                if (error_bits_lfsr[s] <= t.Error_Threshold)
                  Faulty_Lanes_exp[s] = 1'b0;
                else
                  Faulty_Lanes_exp[s] = 1'b1;
              end
              Faulty_Lanes_exp[(NUM_LANES/2)-1 : 0] = 8'hFF;
            end else if (width_degrade_reg == All_Lanes) begin
              for (int s = 0; s < NUM_LANES; s++) begin
                if (error_bits_lfsr[s] <= t.Error_Threshold)
                  Faulty_Lanes_exp[s] = 1'b0;
                else
                  Faulty_Lanes_exp[s] = 1'b1;
              end
            end else begin
              // Unmapped Width_Degrade encodings should fail-safe to all faulty (16'hFFFF)
              Faulty_Lanes_exp = 16'hFFFF;
            end

            // Clear per-lane LFSR error counters at end of test to support back-to-back tests
            for (int s = 0; s < NUM_LANES; s++) begin
              error_bits_lfsr[s] = 0;
            end
          end else begin
            iteration_counter = iteration_counter + 1;
          end
        end

      end else begin
        // Idle (Comparison_EN == 0): clear test progress and expected outputs
        Comparison_Done_exp = 1'b0;
        Faulty_Lanes_exp    = '0;
        mid_process         = 1'b0;
        pattern_counter     = 0;
        iteration_counter   = 0;
        lane_id_flag        = '0;
        for (int s = 0; s < NUM_LANES; s++) begin
          cons_counter[s]    = 0;
          error_bits_lfsr[s] = 0;
        end
      end
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)
    `uvm_info("SB_REPORT", "Per_Lane_MBRX Scoreboard Statistics:", UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Total Transactions: %0d", total_transactions), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Matches:            %0d", match_count), UVM_NONE)
    `uvm_info("SB_REPORT", $sformatf("Mismatches:         %0d", mismatch_count), UVM_NONE)
    `uvm_info("SB_REPORT", "--------------------------------------------------", UVM_NONE)

    if (mismatch_count > 0) begin
      `uvm_error("SB_FAIL", "Scoreboard detected mismatches during simulation.")
    end else begin
      `uvm_info("SB_PASS", "All Per_Lane_MBRX checks passed successfully!", UVM_NONE)
    end
  endfunction
endclass

`endif // PER_LANE_MBRX_SCOREBOARD_SVH
