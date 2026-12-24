`ifndef ENABLE_GENERATOR_MBRX_SCOREBOARD_SVH
`define ENABLE_GENERATOR_MBRX_SCOREBOARD_SVH

class Enable_Generator_MBRX_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(Enable_Generator_MBRX_scoreboard)

  uvm_analysis_export#(Enable_Generator_MBRX_sequence_item)   sb_aimp;
  uvm_tlm_analysis_fifo#(Enable_Generator_MBRX_sequence_item) sb_fifo;

  // Pre-edge sequential shadow state
  bit         valid_d;
  bit         chunk_active;
  bit         test_resp_armed;
  logic [4:0] prev_state = _RESET;
  logic [2:0] width_reg  = 3'b011;

  // Expected 0-cycle combinational outputs for the current transaction
  bit exp_Vchk_EN;
  bit exp_Descr_EN;
  bit exp_Deserializer_EN1;
  bit exp_Deserializer_EN2;
  bit exp_Data_Comparator_EN;
  bit exp_Valid_Detected;
  bit exp_Comparison_Type;
  bit exp_LFSR_SEL;

  int pass_count;
  int error_count;

  function new(string name = "Enable_Generator_MBRX_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sb_aimp = new("sb_aimp", this);
    sb_fifo = new("sb_fifo", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    sb_aimp.connect(sb_fifo.analysis_export);
  endfunction

  task run_phase(uvm_phase phase);
    Enable_Generator_MBRX_sequence_item item;
    bit test_end, next_chunk, next_armed;

    super.run_phase(phase);

    // Drop the first item sampled on mon_cb before any stimulus is driven
    sb_fifo.get(item);

    forever begin
      sb_fifo.get(item);

      exp_Vchk_EN            = 1'b0;
      exp_Descr_EN           = 1'b0;
      exp_Deserializer_EN1   = 1'b0;
      exp_Deserializer_EN2   = 1'b0;
      exp_Data_Comparator_EN = 1'b0;
      exp_Valid_Detected     = 1'b0;
      exp_Comparison_Type    = 1'b0;
      exp_LFSR_SEL           = 1'b0;

      if (!item.RST_n) begin
        valid_d         = 1'b0;
        chunk_active    = 1'b0;
        test_resp_armed = 1'b0;
        prev_state      = _RESET;
        width_reg       = 3'b011;
        check_outputs(item);
        continue;
      end
     if (item.LTSM_State != prev_state) begin
        chunk_active    = 1'b0;
        test_resp_armed = 1'b0;
      end

      test_end           = item.Valid_Frame_Error || item.Detec_succ;
      exp_Valid_Detected = (item.LTSM_State != _RESET) && !valid_d && item.Valid;
      next_chunk         = 1'b0;
      next_armed         = 1'b0;

      // 1. Compute 0-cycle combinational expected outputs from current inputs & pre-edge state
      case (item.LTSM_State)
        _MBINIT_REPAIRVAL, _MBTRAIN_VALVREF,
        _MBTRAIN_VALTRAINCENTER, _MBTRAIN_VALTRAINVREF: begin
          exp_Vchk_EN = test_resp_armed && (exp_Valid_Detected || chunk_active) && !test_end;
          next_chunk  = exp_Vchk_EN;
          next_armed  = test_end ? 1'b0 : (item.Test_Resp || test_resp_armed);
        end

        _MBINIT_REVERSALMB, _MBINIT_REPAIRMB: begin
          exp_Comparison_Type    = 1'b1;
          exp_Data_Comparator_EN = test_resp_armed && (exp_Valid_Detected || chunk_active) && !item.Comparison_Done;
          next_chunk             = exp_Data_Comparator_EN;
          next_armed             = item.Comparison_Done ? 1'b0 : (item.Test_Resp || test_resp_armed);
        end

        _MBTRAIN_DATAVREF, _MBTRAIN_DATATRAINCENTER1, _MBTRAIN_DATATRAINVREF,
        _MBTRAIN_RXDESKEW, _MBTRAIN_DATATRAINCENTER2, _MBTRAIN_LINKSPEED: begin
          exp_LFSR_SEL           = 1'b1;
          exp_Data_Comparator_EN = test_resp_armed && (exp_Valid_Detected || chunk_active) && !item.Comparison_Done;
          exp_Descr_EN           = exp_Data_Comparator_EN;
          next_chunk             = exp_Data_Comparator_EN;
          next_armed             = item.Comparison_Done ? 1'b0 : (item.Test_Resp || test_resp_armed);
        end

        _ACTIVE: begin
          if (width_reg inside {3'b011, 3'b001, 3'b010}) begin
            next_chunk           = exp_Valid_Detected || (chunk_active && !test_end);
            exp_Vchk_EN          = next_chunk;
            exp_Descr_EN         = next_chunk;
            exp_Deserializer_EN1 = next_chunk && (width_reg == 3'b001 || width_reg == 3'b011);
            exp_Deserializer_EN2 = next_chunk && (width_reg == 3'b010 || width_reg == 3'b011);
          end
        end

        default: ; // _RESET and INACTIVE: outputs and next_chunk/next_armed remain 0
      endcase

      // 2. Compare DUT outputs BEFORE advancing sequential shadow state
      check_outputs(item);

      // 3. Advance sequential shadow state for the next transaction
      if (item.LTSM_State == _RESET)
        width_reg = 3'b011;
      else if (item.Width_Degrade_Update && !(chunk_active && !(test_end || item.Comparison_Done)))
        width_reg = item.Width_Degrade;

      chunk_active    = next_chunk;
      test_resp_armed = next_armed;
      valid_d         = item.Valid;
      prev_state      = item.LTSM_State;
    end
  endtask

  function void check_outputs(Enable_Generator_MBRX_sequence_item t);
    if (t.Valid_Detected     !== exp_Valid_Detected     ||
        t.Vchk_EN            !== exp_Vchk_EN            ||
        t.Descr_EN           !== exp_Descr_EN           ||
        t.LFSR_SEL           !== exp_LFSR_SEL           ||
        t.Deserializer_EN1   !== exp_Deserializer_EN1   ||
        t.Deserializer_EN2   !== exp_Deserializer_EN2   ||
        t.Data_Comparator_EN !== exp_Data_Comparator_EN ||
        t.Comparison_Type    !== exp_Comparison_Type) begin
      `uvm_error("ENABLE_GENERATOR_MBRX_SB",
        $sformatf("Mismatch | %s | Exp: Vchk=%0b Descr=%0b Deser1=%0b Deser2=%0b CmpEn=%0b VldDet=%0b CmpType=%0b LfsrSel=%0b",
          t.convert2string(),
          exp_Vchk_EN, exp_Descr_EN, exp_Deserializer_EN1, exp_Deserializer_EN2,
          exp_Data_Comparator_EN, exp_Valid_Detected, exp_Comparison_Type, exp_LFSR_SEL))
      error_count++;
    end
    else begin
      pass_count++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", "==================================================", UVM_NONE)
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", "     ENABLE_GENERATOR_MBRX SCOREBOARD SUMMARY     ", UVM_NONE)
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", "==================================================", UVM_NONE)
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", $sformatf("  Pass Count  : %0d", pass_count), UVM_NONE)
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", $sformatf("  Error Count : %0d", error_count), UVM_NONE)
    `uvm_info("ENABLE_GENERATOR_MBRX_SB", "==================================================", UVM_NONE)
  endfunction

endclass

`endif // ENABLE_GENERATOR_MBRX_SCOREBOARD_SVH
