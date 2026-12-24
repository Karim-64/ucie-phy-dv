`ifndef MBRX_EN_GEN_TLM_ASSEMBLER_SVH
`define MBRX_EN_GEN_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_eg_en_seqr)
`uvm_analysis_imp_decl(_eg_pl_seqr)
`uvm_analysis_imp_decl(_eg_en_mon)
`uvm_analysis_imp_decl(_eg_vc_mon)
`uvm_analysis_imp_decl(_eg_pl_mon)

// Assembles Enable_Generator_MBRX_sequence_item for Enable_Generator_MBRX_scoreboard/subscriber.
// Inputs : en_gen_seqr, per_lane_seqr (Width_Degrade_Update),
//          vchk_mon (Width_Degrade_reg, VFE|Chunk_Err, Detec|Chunk_OK), per_lane_mon (Comparison_Done)
// Outputs: en_gen_mon (all Enable_Generator_U0 outputs)
class mbrx_en_gen_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_en_gen_tlm_assembler)

  uvm_analysis_imp_eg_en_seqr  #(Enable_Generator_MBRX_sequence_item, mbrx_en_gen_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_eg_pl_seqr  #(per_lane_mbrx_sequence_item,         mbrx_en_gen_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_eg_en_mon   #(Enable_Generator_MBRX_sequence_item, mbrx_en_gen_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_eg_vc_mon   #(valid_checker_mbrx_VC_sequence_item, mbrx_en_gen_tlm_assembler) vc_mon_imp;
  uvm_analysis_imp_eg_pl_mon   #(per_lane_mbrx_sequence_item,         mbrx_en_gen_tlm_assembler) pl_mon_imp;

  uvm_analysis_port #(Enable_Generator_MBRX_sequence_item) asm_aport;

  function new(string name = "mbrx_en_gen_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp  = new("en_seqr_imp",  this);
    pl_seqr_imp  = new("pl_seqr_imp",  this);
    en_mon_imp   = new("en_mon_imp",   this);
    vc_mon_imp   = new("vc_mon_imp",   this);
    pl_mon_imp   = new("pl_mon_imp",   this);
    asm_aport    = new("asm_aport",    this);
  endfunction

  virtual function void write_eg_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture RST_n, LTSM_State, Valid, Test_Resp and trigger cycle assembly
  endfunction

  virtual function void write_eg_pl_seqr(per_lane_mbrx_sequence_item t);
    // TODO: Capture Width_Degrade_Update
  endfunction

  virtual function void write_eg_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture Enable_Generator_U0 outputs
  endfunction

  virtual function void write_eg_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    // TODO: Capture MB_RX.Width_Degrade_reg (t.width_degrade) and compute inline ORs
    //       (valid_frame_error | chunk_errored) and (detec_succ | chunk_error_free)
  endfunction

  virtual function void write_eg_pl_mon(per_lane_mbrx_sequence_item t);
    // TODO: Capture Comparison_Done feedback
  endfunction
endclass

`endif // MBRX_EN_GEN_TLM_ASSEMBLER_SVH
