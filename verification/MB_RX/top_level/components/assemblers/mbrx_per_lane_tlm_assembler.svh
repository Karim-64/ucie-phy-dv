`ifndef MBRX_PER_LANE_TLM_ASSEMBLER_SVH
`define MBRX_PER_LANE_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_pl_pl_seqr)
`uvm_analysis_imp_decl(_pl_en_seqr)
`uvm_analysis_imp_decl(_pl_en_mon)
`uvm_analysis_imp_decl(_pl_lf_mon)
`uvm_analysis_imp_decl(_pl_vc_mon)
`uvm_analysis_imp_decl(_pl_pl_mon)

// Assembles per_lane_mbrx_sequence_item every MBCLK cycle using a single
// coalesced NBA event (->> mb_ev) matching mbrx_top_in_tlm_assembler's pattern.
//   - Inputs : per_lane_seqr (Compare_ip, raw Width_Degrade, Width_Degrade_Update),
//              en_gen_seqr (RST_n, LTSM_State), en_gen_mon (Comparison_EN, Comparison_Type),
//              lfsr_mon (LFSR_Pattern), vchk_mon (internal Error_Threshold_reg), static Lanes_IDs
//   - Outputs: per_lane_mon (Comparison_Done, Faulty_Lanes)
class mbrx_per_lane_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_per_lane_tlm_assembler)

  uvm_analysis_imp_pl_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_per_lane_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_pl_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_per_lane_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_pl_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_per_lane_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_pl_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,   mbrx_per_lane_tlm_assembler) lf_mon_imp;
  uvm_analysis_imp_pl_vc_mon  #(valid_checker_mbrx_VC_sequence_item, mbrx_per_lane_tlm_assembler) vc_mon_imp;
  uvm_analysis_imp_pl_pl_mon  #(per_lane_mbrx_sequence_item,         mbrx_per_lane_tlm_assembler) pl_mon_imp;

  uvm_analysis_port #(per_lane_mbrx_sequence_item) asm_aport;

  // Staged sequencer inputs
  logic                            cur_rst_n      = 1'b0,      next_rst_n      = 1'b0;
  logic [4:0]                      cur_state      = _RESET,    next_state      = _RESET;
  logic [NUM_LANES-1:0]            cur_compare_ip = '0,        next_compare_ip = '0;
  logic [WIDTH_DEGRADE_LENGTH-1:0] cur_width_deg  = All_Lanes, next_width_deg  = All_Lanes;
  logic                            cur_width_upd  = 1'b0,      next_width_upd  = 1'b0;

  // Cached Post-NBA monitor samples (edge k)
  logic                              mon_comp_en    = 1'b0;
  logic                              mon_comp_type  = 1'b0;
  logic [NUM_LANES-1:0]              mon_lfsr_pat   = '0;
  logic [ERROR_THRESHOLD_LENGTH-1:0] mon_err_thresh = '0; // internal MB_RX.Error_Threshold_reg
  logic                              mon_comp_done  = 1'b0;
  logic [NUM_LANES-1:0]              mon_faulty     = '0;

  // Coalesced NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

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

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_pl_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    next_compare_ip = t.Compare_ip;
    next_width_deg  = t.Width_Degrade;
    next_width_upd  = t.Width_Degrade_Update;
  endfunction

  virtual function void write_pl_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n = t.RST_n;
    next_state = t.LTSM_State;
  endfunction

  virtual function void write_pl_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_comp_en   = t.Data_Comparator_EN;
    mon_comp_type = t.Comparison_Type;
    schedule_mb_step();
  endfunction

  virtual function void write_pl_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    if (t == null) return;
    mon_lfsr_pat = t.Data_Out;
    schedule_mb_step();
  endfunction

  virtual function void write_pl_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    if (t == null) return;
    mon_err_thresh = t.error_threshold;
    schedule_mb_step();
  endfunction

  virtual function void write_pl_pl_mon(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    mon_comp_done = t.Comparison_Done;
    mon_faulty    = t.Faulty_Lanes;
    schedule_mb_step();
  endfunction

  protected function void emit_mb_cycle();
    per_lane_mbrx_sequence_item item = per_lane_mbrx_sequence_item::type_id::create("pl_asm_item");

    item.RST_n                = cur_rst_n;
    item.Width_Degrade_Update = cur_width_upd;
    item.Width_Degrade        = cur_width_deg;
    item.LTSM_State           = per_lane_mbrx_pkg::LTSM_states'(cur_state);
    for (int s = 0; s < NUM_LANES; s++) begin
      item.Lanes_IDs[s] = {4'b1010, s[7:0], 4'b1010};
    end
    item.LFSR_Pattern         = mon_lfsr_pat;
    item.Compare_ip           = cur_compare_ip;
    item.Error_Threshold      = mon_err_thresh;
    item.Comparison_Type      = mon_comp_type;
    item.Comparison_EN        = mon_comp_en;
    item.Comparison_Done      = mon_comp_done;
    item.Faulty_Lanes         = mon_faulty;

    asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n      = next_rst_n;
    cur_state      = next_state;
    cur_compare_ip = next_compare_ip;
    cur_width_deg  = next_width_deg;
    cur_width_upd  = next_width_upd;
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

`endif // MBRX_PER_LANE_TLM_ASSEMBLER_SVH
