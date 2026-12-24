`ifndef MBRX_LFSR_TLM_ASSEMBLER_SVH
`define MBRX_LFSR_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_lf_en_seqr)
`uvm_analysis_imp_decl(_lf_pl_seqr)
`uvm_analysis_imp_decl(_lf_en_mon)
`uvm_analysis_imp_decl(_lf_lf_mon)

// Assembles All_Lanes_LFSR_MBRX_sequence_item for All_Lanes_LFSR_MBRX_scoreboard/subscriber.
// Inputs : en_gen_seqr (RST_n, Opcode_Synch), per_lane_seqr (Data_In = RD_P),
//          en_gen_mon (EN = Descr_EN, SEL_3 = LFSR_SEL)
// Outputs: lfsr_mon (Data_Out = Descr_Data_Lanes)
class mbrx_lfsr_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_lfsr_tlm_assembler)

  uvm_analysis_imp_lf_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_lfsr_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_lf_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_lfsr_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_lf_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_lfsr_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_lf_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,   mbrx_lfsr_tlm_assembler) lf_mon_imp;

  uvm_analysis_port #(All_Lanes_LFSR_MBRX_sequence_item) asm_aport;

  function new(string name = "mbrx_lfsr_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp = new("en_seqr_imp", this);
    pl_seqr_imp = new("pl_seqr_imp", this);
    en_mon_imp  = new("en_mon_imp",  this);
    lf_mon_imp  = new("lf_mon_imp",  this);
    asm_aport   = new("asm_aport",   this);
  endfunction

  virtual function void write_lf_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture RST_n, Opcode_Synch
  endfunction

  virtual function void write_lf_pl_seqr(per_lane_mbrx_sequence_item t);
    // TODO: Capture Data_In (RD_P)
  endfunction

  virtual function void write_lf_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture EN (Descr_EN), SEL_3 (LFSR_SEL)
  endfunction

  virtual function void write_lf_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    // TODO: Capture Data_Out and broadcast assembled item via asm_aport
  endfunction
endclass

`endif // MBRX_LFSR_TLM_ASSEMBLER_SVH
