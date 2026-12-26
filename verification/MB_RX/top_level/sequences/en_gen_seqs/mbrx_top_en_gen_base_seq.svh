`ifndef MBRX_TOP_EN_GEN_BASE_SEQ_SVH
`define MBRX_TOP_EN_GEN_BASE_SEQ_SVH

typedef enum {
  EN_GEN_MODE_RESET,
  EN_GEN_MODE_IDLE,
  EN_GEN_MODE_ARM_TEST_RESP,
  EN_GEN_MODE_BRINGUP_VALID_WINDOW
} en_gen_seq_mode_e;

// Configurable top-level sequence for Enable_Generator_MBRX_sequencer (MBCLK).
// Owns MB_RX top-level inputs: RST_n, Opcode_Sync (LTSM_State), RVLD_P (Valid), Test_Resp_mb_Sync.
// Enforces Same-Cycle Reactive UVM Matched-Pair Rule (@(drv_cb) at bottom of mbrx_top_en_gen_sc_driver):
//   start_item -> assign/randomize -> p_sequencer.seqr_aport.write(req) -> finish_item.
class mbrx_top_en_gen_base_seq extends uvm_sequence #(Enable_Generator_MBRX_sequence_item);
  `uvm_object_utils(mbrx_top_en_gen_base_seq)
  `uvm_declare_p_sequencer(Enable_Generator_MBRX_sequencer)

  mbrx_top_vseq_cfg cfg;
  en_gen_seq_mode_e mode         = EN_GEN_MODE_IDLE;
  LTSM_states       target_state = _RESET;
  int unsigned      num_cycles   = 1;

  function new(string name = "mbrx_top_en_gen_base_seq");
    super.new(name);
  endfunction

  // Drive exactly 1 MBCLK cycle (Guardrail #5: 1 seq_item per cycle)
  virtual task drive_item(
    input logic       rst_n     = 1'b1,
    input logic [4:0] state     = _RESET,
    input logic       valid     = 1'b0,
    input logic       test_resp = 1'b0
  );
    Enable_Generator_MBRX_sequence_item req;
    req = Enable_Generator_MBRX_sequence_item::type_id::create("req");
    start_item(req);
    req.RST_n                = rst_n;
    req.LTSM_State           = state;
    req.Valid                = valid;
    req.Test_Resp            = test_resp;
    // Non-owned Enable_Generator_MBRX_if fields left idle (unwired at tb_top)
    req.Width_Degrade        = All_Lanes;
    req.Width_Degrade_Update = 1'b0;
    req.Comparison_Done      = 1'b0;
    req.Valid_Frame_Error    = 1'b0;
    req.Detec_succ           = 1'b0;
    p_sequencer.seqr_aport.write(req); // BEFORE finish_item (Matched-Pair Rule)
    finish_item(req);                  // returns at end of driven MBCLK cycle
  endtask

  // Guardrail #6: always trail active sequences with idle cycle(s) so active pins don't stay HIGH
  virtual task drive_idle(input int unsigned n = 1, input logic [4:0] state = _RESET);
    repeat (n) drive_item(.rst_n(1'b1), .state(state), .valid(1'b0), .test_resp(1'b0));
  endtask

  virtual task body();
    if (cfg == null) begin
      if (!uvm_config_db#(mbrx_top_vseq_cfg)::get(m_sequencer, "", "vseq_cfg", cfg))
        `uvm_fatal(get_type_name(), "mbrx_top_vseq_cfg not found in uvm_config_db")
    end

    case (mode)
      EN_GEN_MODE_RESET: begin
        repeat (cfg.reset_mbclk_cycles)
          drive_item(.rst_n(1'b0), .state(_RESET), .valid(1'b0), .test_resp(1'b0));
        repeat (cfg.post_reset_mbclk_cycles)
          drive_item(.rst_n(1'b1), .state(_RESET), .valid(1'b0), .test_resp(1'b0));
      end

      EN_GEN_MODE_IDLE: begin
        drive_idle(num_cycles, target_state);
      end

      // Global Rule #2: Test_Resp_mb_Sync and RVLD_P rising edge never on same MBCLK cycle
      EN_GEN_MODE_ARM_TEST_RESP: begin
        repeat (cfg.test_resp_cycles)
          drive_item(.rst_n(1'b1), .state(target_state), .valid(1'b0), .test_resp(1'b1));
        repeat (cfg.pre_valid_idle_cycles)
          drive_item(.rst_n(1'b1), .state(target_state), .valid(1'b0), .test_resp(1'b0));
      end

      EN_GEN_MODE_BRINGUP_VALID_WINDOW: begin
        for (int cyc = 0; cyc < num_cycles; cyc++) begin
          drive_item(.rst_n(1'b1), .state(target_state), .valid(Valid_Frame[cyc % 8]), .test_resp(1'b0));
        end
      end

      default: drive_idle(1, target_state);
    endcase
  endtask
endclass

`endif // MBRX_TOP_EN_GEN_BASE_SEQ_SVH
