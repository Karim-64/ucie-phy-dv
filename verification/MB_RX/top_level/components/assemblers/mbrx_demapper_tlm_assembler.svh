`ifndef MBRX_DEMAPPER_TLM_ASSEMBLER_SVH
`define MBRX_DEMAPPER_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_dm_en_seqr)
`uvm_analysis_imp_decl(_dm_pl_seqr)
`uvm_analysis_imp_decl(_dm_en_mon)
`uvm_analysis_imp_decl(_dm_vc_mon)
`uvm_analysis_imp_decl(_dm_ds_mon)
`uvm_analysis_imp_decl(_dm_lclk_mon)

// Assembles MBCLK input items (Demapper_MBRX_MB_sequence_item) and forwards
// LCLK output items (Demapper_MBRX_LCLK_sequence_item) to Demapper_MBRX_scoreboard/coverage.
// Note: Async FIFO o_full and o_empty are ignored per top-level architecture rules.
class mbrx_demapper_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_demapper_tlm_assembler)

  // MBCLK input stream sources
  uvm_analysis_imp_dm_en_seqr  #(Enable_Generator_MBRX_sequence_item,        mbrx_demapper_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_dm_pl_seqr  #(per_lane_mbrx_sequence_item,                mbrx_demapper_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_dm_en_mon   #(Enable_Generator_MBRX_sequence_item,        mbrx_demapper_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_dm_vc_mon   #(valid_checker_mbrx_VC_sequence_item,        mbrx_demapper_tlm_assembler) vc_mon_imp;
  uvm_analysis_imp_dm_ds_mon   #(all_lanes_deserializers_mbrx_sequence_item, mbrx_demapper_tlm_assembler) ds_mon_imp;

  // LCLK output stream source (from Demapper_MBRX_LCLK_monitor)
  uvm_analysis_imp_dm_lclk_mon #(Demapper_MBRX_LCLK_sequence_item,           mbrx_demapper_tlm_assembler) lclk_mon_imp;

  // Separate MBCLK-in and LCLK-out analysis ports matching Demapper_MBRX_scoreboard/coverage
  uvm_analysis_port #(Demapper_MBRX_MB_sequence_item)   mb_asm_aport;
  uvm_analysis_port #(Demapper_MBRX_LCLK_sequence_item) lclk_asm_aport;

  function new(string name = "mbrx_demapper_tlm_assembler", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    en_seqr_imp    = new("en_seqr_imp",    this);
    pl_seqr_imp    = new("pl_seqr_imp",    this);
    en_mon_imp     = new("en_mon_imp",     this);
    vc_mon_imp     = new("vc_mon_imp",     this);
    ds_mon_imp     = new("ds_mon_imp",     this);
    lclk_mon_imp   = new("lclk_mon_imp",   this);
    mb_asm_aport   = new("mb_asm_aport",   this);
    lclk_asm_aport = new("lclk_asm_aport", this);
  endfunction

  virtual function void write_dm_en_seqr(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture r_rst_n, ltsm_state
  endfunction

  virtual function void write_dm_pl_seqr(per_lane_mbrx_sequence_item t);
    // TODO: Capture width_degrade_update
  endfunction

  virtual function void write_dm_en_mon(Enable_Generator_MBRX_sequence_item t);
    // TODO: Capture valid_detected
  endfunction

  virtual function void write_dm_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    // TODO: Capture width_degrade (MB_RX.Width_Degrade_reg), deser_done (seq_done),
    //       dete_succ (chunk_error_free), valid_frame_err (chunk_errored)
  endfunction

  virtual function void write_dm_ds_mon(all_lanes_deserializers_mbrx_sequence_item t);
    // TODO: Capture ip_bytes (All_Lanes) and broadcast assembled MB item via mb_asm_aport
  endfunction

  virtual function void write_dm_lclk_mon(Demapper_MBRX_LCLK_sequence_item t);
    // TODO: Forward LCLK output item (pl_data, pl_valid, pl_error, mb_rx_done) via lclk_asm_aport
  endfunction
endclass

`endif // MBRX_DEMAPPER_TLM_ASSEMBLER_SVH
