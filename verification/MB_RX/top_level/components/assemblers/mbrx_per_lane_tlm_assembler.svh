`ifndef MBRX_PER_LANE_TLM_ASSEMBLER_SVH
`define MBRX_PER_LANE_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_pl_pl_seqr)
`uvm_analysis_imp_decl(_pl_en_seqr)
`uvm_analysis_imp_decl(_pl_en_mon)
`uvm_analysis_imp_decl(_pl_lf_mon)
`uvm_analysis_imp_decl(_pl_vc_mon)
`uvm_analysis_imp_decl(_pl_pl_mon)

// Assembles per_lane_mbrx_sequence_item for per_lane_mbrx_scoreboard/subscriber.
// Inputs : per_lane_seqr (Compare_ip, Width_Degrade, Width_Degrade_Update),
//          en_gen_seqr (RST_n, LTSM_State), en_gen_mon (Comparison_EN, Comparison_Type),
//          lfsr_mon (LFSR_Pattern), vchk_mon (Error_Threshold_reg), static Lanes_IDs
// Outputs: per_lane_mon (Comparison_Done, Faulty_Lanes)
class mbrx_per_lane_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_per_lane_tlm_assembler)

  uvm_analysis_imp_pl_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_per_lane_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_pl_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_per_lane_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_pl_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_per_lane_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_pl_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,   mbrx_per_lane_tlm_assembler) lf_mon_imp;
  uvm_analysis_imp_pl_vc_mon  #(valid_checker_mbrx_VC_sequence_item, mbrx_per_lane_tlm_assembler) vc_mon_imp;
  uvm_analysis_imp_pl_pl_mon  #(per_lane_mbrx_sequence_item,         mbrx_per_lane_tlm_assembler) pl_mon_imp;

  uvm_analysis_port #(per_lane_mbrx_sequence_item) asm_aport;

  function new(string name = "mbrx_per_lane_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    pl_seqr_imp = new("pl_seqr_imp", this);
    en_seqr_imp = new("en_seqr_imp", this);
    en_mon_imp  = new("en_mon_imp",  this);
    lf_mon_imp  = new("lf_mon_imp",  this);
    vc_mon_imp  = new("vc_mon_imp",  this);
    pl_mon_imp  = new("pl_mon_imp",  this);
    asm_aport   = new("asm_aport",   this);
  endfunction

  virtual function void write_pl_pl_seqr(per_lane_mbrx_sequence_item t);
    // TODO: Capture Compare_ip (RD_P), raw Width_Degrade, Width_Degrade_Update
  endfunction

  virtual function void write_pl_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture RST_n, LTSM_State
  endfunction

  virtual function void write_pl_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture Data_Comparator_EN (Comparison_EN) and Comparison_Type
  endfunction

  virtual function void write_pl_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    // TODO: Capture Data_Out (LFSR_Pattern)
  endfunction

  virtual function void write_pl_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    // TODO: Capture error_threshold (sampled internal Error_Threshold_reg)
  endfunction

  virtual function void write_pl_pl_mon(per_lane_mbrx_sequence_item t);
    // TODO: Capture Comparison_Done, Faulty_Lanes + static Lanes_IDs and broadcast via asm_aport
  endfunction
endclass

`endif // MBRX_PER_LANE_TLM_ASSEMBLER_SVH
