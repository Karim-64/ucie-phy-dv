`ifndef MBRX_VCHK_TLM_ASSEMBLER_SVH
`define MBRX_VCHK_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_vc_en_seqr)
`uvm_analysis_imp_decl(_vc_pl_seqr)
`uvm_analysis_imp_decl(_vc_en_mon)
`uvm_analysis_imp_decl(_vc_vc_mon)

// Assembles valid_checker_mbrx_VC_sequence_item every MBCLK cycle using a single
// coalesced NBA event (->> mb_ev) matching mbrx_top_in_tlm_assembler's pattern.
//   - Inputs : en_gen_seqr (rst_n, ltsm_state, sampled_bit), per_lane_seqr (raw width_degrade,
//              width_degrade_update), en_gen_mon (valid_en = Vchk_EN), vchk_mon (Error_Threshold_reg)
//   - Outputs: vchk_mon (seq_done, detec_succ, valid_frame_error, chunk_error_free, chunk_errored)
class mbrx_vchk_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_vchk_tlm_assembler)

  uvm_analysis_imp_vc_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_vchk_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_vc_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_vchk_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_vc_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_vchk_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_vc_vc_mon  #(valid_checker_mbrx_VC_sequence_item, mbrx_vchk_tlm_assembler) vc_mon_imp;

  uvm_analysis_port #(valid_checker_mbrx_VC_sequence_item) asm_aport;

  // Staged sequencer inputs
  logic                            cur_rst_n     = 1'b0,      next_rst_n     = 1'b0;
  logic [4:0]                      cur_state     = _RESET,    next_state     = _RESET;
  logic                            cur_valid     = 1'b0,      next_valid     = 1'b0;
  logic [WIDTH_DEGRADE_LENGTH-1:0] cur_width_deg = All_Lanes, next_width_deg = All_Lanes;
  logic                            cur_width_upd = 1'b0,      next_width_upd = 1'b0;

  // Cached Post-NBA monitor samples (edge k)
  logic                              mon_valid_en         = 1'b0;
  logic [ERROR_THRESHOLD_LENGTH-1:0] mon_err_thresh       = '0; // internal MB_RX.Error_Threshold_reg
  logic                              mon_seq_done         = 1'b0;
  logic                              mon_detec_succ       = 1'b0;
  logic                              mon_valid_frame_err  = 1'b0;
  logic                              mon_chunk_error_free = 1'b0;
  logic                              mon_chunk_errored    = 1'b0;

  // Coalesced NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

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

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_vc_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n = t.RST_n;
    next_state = t.LTSM_State;
    next_valid = t.Valid;
  endfunction

  virtual function void write_vc_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    next_width_deg = t.Width_Degrade;
    next_width_upd = t.Width_Degrade_Update;
  endfunction

  virtual function void write_vc_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_valid_en = t.Vchk_EN;
    schedule_mb_step();
  endfunction

  virtual function void write_vc_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    if (t == null) return;
    mon_err_thresh       = t.error_threshold;
    mon_seq_done         = t.seq_done;
    mon_detec_succ       = t.detec_succ;
    mon_valid_frame_err  = t.valid_frame_error;
    mon_chunk_error_free = t.chunk_error_free;
    mon_chunk_errored    = t.chunk_errored;
    schedule_mb_step();
  endfunction

  protected function void emit_mb_cycle();
    valid_checker_mbrx_VC_sequence_item item = valid_checker_mbrx_VC_sequence_item::type_id::create("vc_asm_item");

    item.rst_n                = cur_rst_n;
    item.ltsm_state           = LTSM_states'(cur_state);
    item.sampled_bit          = cur_valid;
    item.valid_en             = mon_valid_en;
    item.width_degrade_update = cur_width_upd;
    item.width_degrade        = cur_width_deg;
    item.error_threshold      = mon_err_thresh;

    item.seq_done             = mon_seq_done;
    item.detec_succ           = mon_detec_succ;
    item.valid_frame_error    = mon_valid_frame_err;
    item.chunk_error_free     = mon_chunk_error_free;
    item.chunk_errored        = mon_chunk_errored;

    asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n     = next_rst_n;
    cur_state     = next_state;
    cur_valid     = next_valid;
    cur_width_deg = next_width_deg;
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

`endif // MBRX_VCHK_TLM_ASSEMBLER_SVH
