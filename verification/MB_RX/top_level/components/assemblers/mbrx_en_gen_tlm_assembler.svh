`ifndef MBRX_EN_GEN_TLM_ASSEMBLER_SVH
`define MBRX_EN_GEN_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_eg_en_seqr)
`uvm_analysis_imp_decl(_eg_pl_seqr)
`uvm_analysis_imp_decl(_eg_en_mon)
`uvm_analysis_imp_decl(_eg_vc_mon)
`uvm_analysis_imp_decl(_eg_pl_mon)

// Assembles Enable_Generator_MBRX_sequence_item every MBCLK cycle using a single
// coalesced NBA event (->> mb_ev) matching mbrx_top_in_tlm_assembler's pattern.
//   - Sequencer inputs are staged (next_*) in Active and committed to cur_* after
//     Post-NBA emission so edge k-1's driven inputs pair with edge k's DUT outputs.
//   - Inputs : en_gen_seqr (RST_n, LTSM_State, Valid, Test_Resp),
//              per_lane_seqr (Width_Degrade_Update),
//              vchk_mon (Width_Degrade_reg, VFE|Chunk_Err, Detec|Chunk_OK),
//              per_lane_mon (Comparison_Done)
//   - Outputs: en_gen_mon (all Enable_Generator_U0 outputs)
class mbrx_en_gen_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_en_gen_tlm_assembler)

  uvm_analysis_imp_eg_en_seqr  #(Enable_Generator_MBRX_sequence_item, mbrx_en_gen_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_eg_pl_seqr  #(per_lane_mbrx_sequence_item,         mbrx_en_gen_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_eg_en_mon   #(Enable_Generator_MBRX_sequence_item, mbrx_en_gen_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_eg_vc_mon   #(valid_checker_mbrx_VC_sequence_item, mbrx_en_gen_tlm_assembler) vc_mon_imp;
  uvm_analysis_imp_eg_pl_mon   #(per_lane_mbrx_sequence_item,         mbrx_en_gen_tlm_assembler) pl_mon_imp;

  uvm_analysis_port #(Enable_Generator_MBRX_sequence_item) asm_aport;

  // Staged sequencer inputs (cur_* = active on this edge's DUT eval, next_* = driven for next edge)
  logic       cur_rst_n = 1'b0, next_rst_n = 1'b0;
  logic [4:0] cur_state = _RESET, next_state = _RESET;
  logic       cur_valid = 1'b0, next_valid = 1'b0;
  logic       cur_test_resp = 1'b0, next_test_resp = 1'b0;
  logic       cur_width_upd = 1'b0, next_width_upd = 1'b0;

  // Cached Post-NBA monitor samples (edge k)
  logic [2:0] mon_width_degrade_reg = All_Lanes;
  logic       mon_vfe_or_chunk_err  = 1'b0;
  logic       mon_det_or_chunk_ok   = 1'b0;
  logic       mon_comp_done         = 1'b0;

  logic       mon_vchk_en           = 1'b0;
  logic       mon_descr_en          = 1'b0;
  logic       mon_deser_en1         = 1'b0;
  logic       mon_deser_en2         = 1'b0;
  logic       mon_data_comp_en      = 1'b0;
  logic       mon_valid_detected    = 1'b0;
  logic       mon_comp_type         = 1'b0;
  logic       mon_lfsr_sel          = 1'b0;

  // Coalesced NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

  function new(string name = "mbrx_en_gen_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp = new("en_seqr_imp", this);
    pl_seqr_imp = new("pl_seqr_imp", this);
    en_mon_imp  = new("en_mon_imp",  this);
    vc_mon_imp  = new("vc_mon_imp",  this);
    pl_mon_imp  = new("pl_mon_imp",  this);
    asm_aport   = new("asm_aport",   this);
  endfunction

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_eg_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n     = t.RST_n;
    next_state     = t.LTSM_State;
    next_valid     = t.Valid;
    next_test_resp = t.Test_Resp;
  endfunction

  virtual function void write_eg_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    next_width_upd = t.Width_Degrade_Update;
  endfunction

  virtual function void write_eg_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_vchk_en        = t.Vchk_EN;
    mon_descr_en       = t.Descr_EN;
    mon_deser_en1      = t.Deserializer_EN1;
    mon_deser_en2      = t.Deserializer_EN2;
    mon_data_comp_en   = t.Data_Comparator_EN;
    mon_valid_detected = t.Valid_Detected;
    mon_comp_type      = t.Comparison_Type;
    mon_lfsr_sel       = t.LFSR_SEL;
    schedule_mb_step();
  endfunction

  virtual function void write_eg_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    if (t == null) return;
    mon_width_degrade_reg = t.width_degrade;
    mon_vfe_or_chunk_err  = t.valid_frame_error | t.chunk_errored;
    mon_det_or_chunk_ok   = t.detec_succ        | t.chunk_error_free;
    schedule_mb_step();
  endfunction

  virtual function void write_eg_pl_mon(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    mon_comp_done = t.Comparison_Done;
    schedule_mb_step();
  endfunction

  protected function void emit_mb_cycle();
    Enable_Generator_MBRX_sequence_item item = Enable_Generator_MBRX_sequence_item::type_id::create("eg_asm_item");

    item.RST_n                = cur_rst_n;
    item.LTSM_State           = cur_state;
    item.Width_Degrade        = mon_width_degrade_reg;
    item.Width_Degrade_Update = cur_width_upd;
    item.Valid                = cur_valid;
    item.Comparison_Done      = mon_comp_done;
    item.Valid_Frame_Error    = mon_vfe_or_chunk_err;
    item.Detec_succ           = mon_det_or_chunk_ok;
    item.Test_Resp            = cur_test_resp;

    item.Vchk_EN              = mon_vchk_en;
    item.Descr_EN             = mon_descr_en;
    item.Deserializer_EN1     = mon_deser_en1;
    item.Deserializer_EN2     = mon_deser_en2;
    item.Data_Comparator_EN   = mon_data_comp_en;
    item.Valid_Detected       = mon_valid_detected;
    item.Comparison_Type      = mon_comp_type;
    item.LFSR_SEL             = mon_lfsr_sel;

    asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n     = next_rst_n;
    cur_state     = next_state;
    cur_valid     = next_valid;
    cur_test_resp = next_test_resp;
    cur_width_upd = next_width_upd;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(mb_ev);
      mb_ev_pending = 1'b0;
      emit_mb_cycle();
    end
  endtask
endclass

`endif // MBRX_EN_GEN_TLM_ASSEMBLER_SVH
