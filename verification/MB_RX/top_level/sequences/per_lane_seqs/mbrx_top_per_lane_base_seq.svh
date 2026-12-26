`ifndef MBRX_TOP_PER_LANE_BASE_SEQ_SVH
`define MBRX_TOP_PER_LANE_BASE_SEQ_SVH

typedef enum {
  PER_LANE_MODE_IDLE,
  PER_LANE_MODE_WIDTH_UPD,
  PER_LANE_MODE_LANE_ID_WINDOW
} per_lane_seq_mode_e;

// Configurable top-level sequence for per_lane_mbrx_sequencer (MBCLK).
// Owns MB_RX top-level inputs: RD_P (Compare_ip), width_degrade2 (Width_Degrade),
// Width_Degrade_Update_Sync (Width_Degrade_Update).
// Enforces Same-Cycle Reactive UVM Matched-Pair Rule (@(drv_cb) at bottom of mbrx_top_per_lane_sc_driver):
//   start_item -> assign/randomize -> p_sequencer.seqr_aport.write(req) -> finish_item.
class mbrx_top_per_lane_base_seq extends uvm_sequence #(per_lane_mbrx_sequence_item);
  `uvm_object_utils(mbrx_top_per_lane_base_seq)
  `uvm_declare_p_sequencer(per_lane_mbrx_sequencer)

  mbrx_top_vseq_cfg                cfg;
  per_lane_seq_mode_e              mode       = PER_LANE_MODE_IDLE;
  logic [WIDTH_DEGRADE_LENGTH-1:0] cur_width  = All_Lanes;
  int unsigned                     num_cycles = 1;

  function new(string name = "mbrx_top_per_lane_base_seq");
    super.new(name);
  endfunction

  // Drive exactly 1 MBCLK cycle (Guardrail #5: 1 seq_item per cycle)
  virtual task drive_item(
    input logic [NUM_LANES-1:0]            rd_p                 = '0,
    input logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade        = All_Lanes,
    input logic                            width_degrade_update = 1'b0
  );
    per_lane_mbrx_sequence_item req;
    req = per_lane_mbrx_sequence_item::type_id::create("req");
    start_item(req);
    req.Compare_ip           = rd_p;
    req.Width_Degrade        = width_degrade;
    req.Width_Degrade_Update = width_degrade_update;
    // Non-owned per_lane_mbrx_if fields left idle (unwired at tb_top)
    req.RST_n                = 1'b1;
    req.LTSM_State           = per_lane_mbrx_pkg::_RESET;
    req.LFSR_Pattern         = '0;
    req.Error_Threshold      = '0;
    req.Comparison_Type      = 1'b0;
    req.Comparison_EN        = 1'b0;
    p_sequencer.seqr_aport.write(req); // BEFORE finish_item (Matched-Pair Rule)
    finish_item(req);                  // returns at end of driven MBCLK cycle
  endtask

  // Guardrail #6: always trail active sequences with idle cycle(s) so active pins don't stay HIGH
  virtual task drive_idle(input int unsigned n = 1, input logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade = All_Lanes);
    repeat (n) drive_item(.rd_p('0), .width_degrade(width_degrade), .width_degrade_update(1'b0));
  endtask

  // Generates 1 bit of the 2,048-UI Per-Lane ID stream for a given lane according to cfg.plid_lane_mode[lane]
  protected function logic gen_lane_id_bit(input int lane, input int iter, input int p);
    logic [15:0] lane_id   = {4'b1010, lane[7:0], 4'b1010};
    logic        clean_bit = lane_id[p];

    case (cfg.plid_lane_mode[lane])
      PLID_PAT_ALL_PASS: begin
        return clean_bit;
      end

      PLID_PAT_EXACT_16_EARLY: begin
        return (iter < Suff_Frames) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_EXACT_16_MID: begin
        return (iter >= 40 && iter < (40 + Suff_Frames)) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_EXACT_16_LATE: begin
        return (iter >= (Iteration_Count_Lane_ID - Suff_Frames)) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_NON_CONS_16: begin
        // 15 clean [0..14] + 1 error [15] + 15 clean [16..30] -> 30 total clean, max streak 15 (FAIL)
        if ((iter < (Suff_Frames - 1)) || (iter >= Suff_Frames && iter < (2 * Suff_Frames - 1)))
          return clean_bit;
        else
          return (p == 0) ? ~clean_bit : clean_bit;
      end

      PLID_PAT_15_CONS: begin
        return (iter < (Suff_Frames - 1)) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_SMALL_STREAK: begin
        return (iter < 8) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_ALL_WRONG: begin
        return (p == 0) ? ~clean_bit : clean_bit;
      end

      PLID_PAT_MORE_THAN_16: begin
        return (iter < (2 * Suff_Frames)) ? clean_bit : ((p == 0) ? ~clean_bit : clean_bit);
      end

      PLID_PAT_15_PLUS_LAST_BIT_ERR: begin
        if (iter < (Suff_Frames - 1))
          return clean_bit;
        else if (iter == (Suff_Frames - 1))
          return (p == (Pattern_Length - 1)) ? ~clean_bit : clean_bit;
        else
          return (p == 0) ? ~clean_bit : clean_bit;
      end

      PLID_PAT_LATE_LAST_BIT_ERR: begin
        if (iter < (Iteration_Count_Lane_ID - Suff_Frames))
          return (p == 0) ? ~clean_bit : clean_bit;
        else if (iter == (Iteration_Count_Lane_ID - 1))
          return (p == (Pattern_Length - 1)) ? ~clean_bit : clean_bit;
        else
          return clean_bit;
      end

      PLID_PAT_SHIFTED: begin
        int unsigned sh = cfg.plid_lane_shift[lane] % Pattern_Length;
        return lane_id[(p + sh) % Pattern_Length];
      end

      default: return clean_bit;
    endcase
  endfunction

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(mbrx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal(get_type_name(), "mbrx_top_vseq_cfg not found in uvm_config_db")
    end

    case (mode)
      PER_LANE_MODE_IDLE: begin
        drive_idle(num_cycles, cur_width);
      end

      PER_LANE_MODE_WIDTH_UPD: begin
        repeat (cfg.width_upd_cycles)
          drive_item(.rd_p('0), .width_degrade(cur_width), .width_degrade_update(1'b1));
        drive_idle(1, cur_width);
      end

      PER_LANE_MODE_LANE_ID_WINDOW: begin
        for (int iter = 0; iter < Iteration_Count_Lane_ID; iter++) begin
          for (int p = 0; p < Pattern_Length; p++) begin
            int                              cyc       = iter * Pattern_Length + p;
            logic [NUM_LANES-1:0]            rd_vec;
            logic [WIDTH_DEGRADE_LENGTH-1:0] wd_drive  = cur_width;
            logic                            upd_drive = 1'b0;

            for (int s = 0; s < NUM_LANES; s++) begin
              rd_vec[s] = gen_lane_id_bit(s, iter, p);
            end

            if (cfg.plid_inject_mid_width_upd && (cyc == cfg.plid_mid_width_cycle)) begin
              wd_drive  = cfg.plid_mid_width_val;
              upd_drive = 1'b1;
            end else if (cfg.plid_toggle_width_no_upd) begin
              wd_drive  = cfg.plid_no_upd_width_val;
              upd_drive = 1'b0;
            end

            drive_item(.rd_p(rd_vec), .width_degrade(wd_drive), .width_degrade_update(upd_drive));
          end
        end
      end

      default: drive_idle(1, cur_width);
    endcase
  endtask
endclass

`endif // MBRX_TOP_PER_LANE_BASE_SEQ_SVH
