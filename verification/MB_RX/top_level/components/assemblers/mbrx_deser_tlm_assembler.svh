`ifndef MBRX_DESER_TLM_ASSEMBLER_SVH
`define MBRX_DESER_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_ds_en_seqr)
`uvm_analysis_imp_decl(_ds_en_mon)
`uvm_analysis_imp_decl(_ds_lf_mon)
`uvm_analysis_imp_decl(_ds_ds_mon)

// Assembles all_lanes_deserializers_mbrx_sequence_item for all_lanes_deserializers_mbrx_scoreboard/subscriber.
// Inputs : en_gen_seqr (RST_n), en_gen_mon (Deserializer_EN1/2), lfsr_mon (Data_Lanes)
// Outputs: deser_mon (All_Lanes[127:0])
class mbrx_deser_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_deser_tlm_assembler)

  uvm_analysis_imp_ds_en_seqr #(Enable_Generator_MBRX_sequence_item,        mbrx_deser_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_ds_en_mon  #(Enable_Generator_MBRX_sequence_item,        mbrx_deser_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_ds_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,          mbrx_deser_tlm_assembler) lf_mon_imp;
  uvm_analysis_imp_ds_ds_mon  #(all_lanes_deserializers_mbrx_sequence_item, mbrx_deser_tlm_assembler) ds_mon_imp;

  uvm_analysis_port #(all_lanes_deserializers_mbrx_sequence_item) asm_aport;

  function new(string name = "mbrx_deser_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp = new("en_seqr_imp", this);
    en_mon_imp  = new("en_mon_imp",  this);
    lf_mon_imp  = new("lf_mon_imp",  this);
    ds_mon_imp  = new("ds_mon_imp",  this);
    asm_aport   = new("asm_aport",   this);
  endfunction

  virtual function void write_ds_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture RST_n
  endfunction

  virtual function void write_ds_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture Deserializer_EN1, Deserializer_EN2
  endfunction

  virtual function void write_ds_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    // TODO: Capture Data_Lanes (Descr_Data_Lanes)
  endfunction

  virtual function void write_ds_ds_mon(all_lanes_deserializers_mbrx_sequence_item t);
    // TODO: Capture All_Lanes and broadcast assembled item via asm_aport
  endfunction
endclass

`endif // MBRX_DESER_TLM_ASSEMBLER_SVH
