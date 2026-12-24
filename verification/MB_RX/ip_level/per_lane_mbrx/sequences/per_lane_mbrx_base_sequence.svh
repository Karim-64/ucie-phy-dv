`ifndef PER_LANE_MBRX_BASE_SEQUENCE_SVH
`define PER_LANE_MBRX_BASE_SEQUENCE_SVH

class per_lane_mbrx_base_sequence extends uvm_sequence #(per_lane_mbrx_sequence_item);
  `uvm_object_utils(per_lane_mbrx_base_sequence)
  `uvm_declare_p_sequencer(per_lane_mbrx_sequencer)

  per_lane_mbrx_sequence_item req;

  // Common configuration variables
  logic [WIDTH_DEGRADE_LENGTH-1:0] valid_widths [3] = '{All_Lanes, Least_Sig_Lanes, Most_Sig_Lanes};

  function new(string name = "per_lane_mbrx_base_sequence");
    super.new(name);
  endfunction

  // ---------------------------------------------------------------------------
  // Common Helper Tasks
  // ---------------------------------------------------------------------------

  // Assert asynchronous active-low reset with all other inputs randomized
  virtual task apply_reset(int unsigned cycles = 1);
    repeat (cycles) begin
      `uvm_do_with(req, {
        RST_n == 1'b0;
      })
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  // Deassert Comparison_EN between tests (mandatory inter-test handshake)
  virtual task deassert_comparison_en(int unsigned cycles = 2);
    repeat (cycles) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == 1'b0;
        Comparison_EN        == 1'b0;
      })
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  // Update operational width while idle (Comparison_EN == 0)
  virtual task set_width_degrade(logic [WIDTH_DEGRADE_LENGTH-1:0] wd);
    `uvm_do_with(req, {
      RST_n                == 1'b1;
      LTSM_State           != _RESET;
      Comparison_EN        == 1'b0;
      Width_Degrade_Update == 1'b1;
      Width_Degrade        == wd;
    })
    p_sequencer.seqr_aport.write(req);
  endtask

  // ---------------------------------------------------------------------------
  // Mode 2 (LFSR Pattern Test) Helpers
  // ---------------------------------------------------------------------------

  // Generate 4096-cycle LFSR_Pattern and Compare_ip streams with exact num_errors per lane
  virtual function void prepare_lfsr_data(
    input  int unsigned          num_errors,
    output logic [NUM_LANES-1:0] lfsr_data [Iteration_Count_LFSR],
    output logic [NUM_LANES-1:0] comp_data [Iteration_Count_LFSR]
  );
    for (int cyc = 0; cyc < Iteration_Count_LFSR; cyc++) begin
      lfsr_data[cyc] = $urandom();
      if (cyc < num_errors)
        comp_data[cyc] = ~lfsr_data[cyc];
      else
        comp_data[cyc] = lfsr_data[cyc];
    end
  endfunction

  // Takes two data inputs for the full 4096 cycles and sends 2 bits per lane each cycle for comparison
  virtual task send_lfsr_pattern(
    input logic [NUM_LANES-1:0]              lfsr_data [Iteration_Count_LFSR],
    input logic [NUM_LANES-1:0]              comp_data [Iteration_Count_LFSR],
    input logic [ERROR_THRESHOLD_LENGTH-1:0] threshold,
    input bit                                deassert_en = 1'b1
  );
    for (int cyc = 0; cyc < Iteration_Count_LFSR; cyc++) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == 1'b0;
        Comparison_EN        == 1'b1;
        Comparison_Type      == 1'b0;
        Error_Threshold      == threshold;
        LFSR_Pattern         == lfsr_data[cyc];
        Compare_ip           == comp_data[cyc];
      })
      p_sequencer.seqr_aport.write(req);
    end
    if (deassert_en)
      deassert_comparison_en(2);
  endtask

  // ---------------------------------------------------------------------------
  // Mode 1 (Per-Lane ID Test) Helpers
  // ---------------------------------------------------------------------------

  // Generate 16-bit Lane IDs and 2048-cycle Compare_ip stream with a clean streak of streak_len frames starting at start_iter
  virtual function void prepare_lane_id_data(
    input  int unsigned               streak_len,
    input  int unsigned               start_iter,
    output logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0],
    output logic [NUM_LANES-1:0]      comp_data [Iteration_Count_Lane_ID * Pattern_Length]
  );
    for (int s = 0; s < NUM_LANES; s++) begin
      lane_ids_data[s] = $urandom();
    end

    for (int iter = 0; iter < Iteration_Count_Lane_ID; iter++) begin
      bit is_clean_iter = (iter >= start_iter) && (iter < (start_iter + streak_len));
      for (int bit_idx = 0; bit_idx < Pattern_Length; bit_idx++) begin
        int cyc = iter * Pattern_Length + bit_idx;
        for (int s = 0; s < NUM_LANES; s++) begin
          if (!is_clean_iter && (bit_idx == 0))
            comp_data[cyc][s] = ~lane_ids_data[s][bit_idx];
          else
            comp_data[cyc][s] = lane_ids_data[s][bit_idx];
        end
      end
    end
  endfunction

  // Sends Lane ID pattern and Compare_ip across the full 2048-cycle (128x16) Per-Lane ID window
  virtual task send_lane_id_pattern(
    input logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0],
    input logic [NUM_LANES-1:0]      comp_data [Iteration_Count_Lane_ID * Pattern_Length],
    input bit                        deassert_en = 1'b1
  );
    for (int cyc = 0; cyc < Iteration_Count_Lane_ID * Pattern_Length; cyc++) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == 1'b0;
        Comparison_EN        == 1'b1;
        Comparison_Type      == 1'b1;
        foreach (Lanes_IDs[s]) Lanes_IDs[s] == lane_ids_data[s];
        Compare_ip           == comp_data[cyc];
      })
      p_sequencer.seqr_aport.write(req);
    end
    if (deassert_en)
      deassert_comparison_en(2);
  endtask

  // ---------------------------------------------------------------------------
  // Corner-Case Helpers (Bit-Shifted Pattern, Partial Windows, Mid-Test Events)
  // ---------------------------------------------------------------------------

  // Generate a bit-shifted Per-Lane ID stream (pattern shifted by bit_offset cycles, non-16-cycle aligned)
  virtual function void prepare_lane_id_bit_shifted_data(
    input  int unsigned               bit_offset,
    output logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0],
    output logic [NUM_LANES-1:0]      comp_data [Iteration_Count_Lane_ID * Pattern_Length]
  );
    for (int s = 0; s < NUM_LANES; s++) begin
      // Non-periodic 16-bit pattern per lane so shifting by 1..15 bits always causes mismatches
      lane_ids_data[s] = 16'hA53C ^ s[15:0];
    end

    for (int cyc = 0; cyc < Iteration_Count_Lane_ID * Pattern_Length; cyc++) begin
      int shifted_bit = (cyc + bit_offset) % Pattern_Length;
      for (int s = 0; s < NUM_LANES; s++) begin
        comp_data[cyc][s] = lane_ids_data[s][shifted_bit];
      end
    end
  endfunction

  // Drive a partial LFSR window of num_cycles (without deasserting Comparison_EN at the end)
  virtual task send_lfsr_partial(
    input int unsigned                       num_cycles,
    input logic [NUM_LANES-1:0]              lfsr_data [Iteration_Count_LFSR],
    input logic [NUM_LANES-1:0]              comp_data [Iteration_Count_LFSR],
    input logic [ERROR_THRESHOLD_LENGTH-1:0] threshold
  );
    for (int cyc = 0; cyc < num_cycles; cyc++) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == 1'b0;
        Comparison_EN        == 1'b1;
        Comparison_Type      == 1'b0;
        Error_Threshold      == threshold;
        LFSR_Pattern         == lfsr_data[cyc];
        Compare_ip           == comp_data[cyc];
      })
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  // Drive a partial Per-Lane ID window of num_cycles (without deasserting Comparison_EN at the end)
  virtual task send_lane_id_partial(
    input int unsigned               num_cycles,
    input logic [Pattern_Length-1:0] lane_ids_data [NUM_LANES-1:0],
    input logic [NUM_LANES-1:0]      comp_data [Iteration_Count_Lane_ID * Pattern_Length]
  );
    for (int cyc = 0; cyc < num_cycles; cyc++) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == 1'b0;
        Comparison_EN        == 1'b1;
        Comparison_Type      == 1'b1;
        foreach (Lanes_IDs[s]) Lanes_IDs[s] == lane_ids_data[s];
        Compare_ip           == comp_data[cyc];
      })
      p_sequencer.seqr_aport.write(req);
    end
  endtask

  // Drive a full 4096-cycle LFSR window while asserting Width_Degrade_Update mid-test on update_cyc
  virtual task send_lfsr_with_mid_width_update(
    input logic [NUM_LANES-1:0]              lfsr_data [Iteration_Count_LFSR],
    input logic [NUM_LANES-1:0]              comp_data [Iteration_Count_LFSR],
    input logic [ERROR_THRESHOLD_LENGTH-1:0] threshold,
    input int unsigned                       update_cyc,
    input logic [WIDTH_DEGRADE_LENGTH-1:0]   new_wd
  );
    for (int cyc = 0; cyc < Iteration_Count_LFSR; cyc++) begin
      `uvm_do_with(req, {
        RST_n                == 1'b1;
        LTSM_State           != _RESET;
        Width_Degrade_Update == (cyc == update_cyc);
        Width_Degrade        == new_wd;
        Comparison_EN        == 1'b1;
        Comparison_Type      == 1'b0;
        Error_Threshold      == threshold;
        LFSR_Pattern         == lfsr_data[cyc];
        Compare_ip           == comp_data[cyc];
      })
      p_sequencer.seqr_aport.write(req);
    end
    deassert_comparison_en(2);
  endtask

  virtual task body();
    apply_reset(1);
  endtask
endclass

`endif // PER_LANE_MBRX_BASE_SEQUENCE_SVH
