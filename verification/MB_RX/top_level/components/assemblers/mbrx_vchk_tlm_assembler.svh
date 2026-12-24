`ifndef MBRX_VCHK_TLM_ASSEMBLER_SVH
`define MBRX_VCHK_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_vc_en_seqr)
`uvm_analysis_imp_decl(_vc_pl_seqr)
`uvm_analysis_imp_decl(_vc_en_mon)
`uvm_analysis_imp_decl(_vc_vc_mon)

// Assembles valid_checker_mbrx_VC_sequence_item for valid_checker_mbrx_scoreboard/coverage.
// Inputs : en_gen_seqr (rst_n, ltsm_state, sampled_bit), per_lane_seqr (width_degrade, width_degrade_update),
//          en_gen_mon (valid_en = Vchk_EN), vchk_mon (internal Error_Threshold_reg)
// Outputs: vchk_mon (seq_done, detec_succ, valid_frame_error, chunk_error_free, chunk_errored)
class mbrx_vchk_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_vchk_tlm_assembler)

  uvm_analysis_imp_vc_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_vchk_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_vc_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_vchk_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_vc_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_vchk_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_vc_vc_mon  #(valid_checker_mbrx_VC_sequence_item, mbrx_vchk_tlm_assembler) vc_mon_imp;

  uvm_analysis_port #(valid_checker_mbrx_VC_sequence_item) asm_aport;

  function new(string name = "mbrx_vchk_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp = new("en_seqr_imp", this);
    pl_seqr_imp = new("pl_seqr_imp", this);
    en_mon_imp  = new("en_mon_imp",  this);
    vc_mon_imp  = new("vc_mon_imp",  this);
    asm_aport   = new("asm_aport",   this);
  endfunction

  virtual function void write_vc_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture rst_n, ltsm_state, sampled_bit (RVLD_P)
  endfunction

  virtual function void write_vc_pl_seqr(per_lane_mbrx_sequence_item t);
    // TODO: Capture raw width_degrade and width_degrade_update
  endfunction

  virtual function void write_vc_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture valid_en (Vchk_EN)
  endfunction

  virtual function void write_vc_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    // TODO: Capture error_threshold (Error_Threshold_reg) and Valid_Checker outputs; broadcast via asm_aport
  endfunction
endclass

`endif // MBRX_VCHK_TLM_ASSEMBLER_SVH
