`ifndef MBRX_DEMAPPER_TLM_ASSEMBLER_SVH
`define MBRX_DEMAPPER_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_dm_en_seqr)
`uvm_analysis_imp_decl(_dm_pl_seqr)
`uvm_analysis_imp_decl(_dm_en_mon)
`uvm_analysis_imp_decl(_dm_vc_mon)
`uvm_analysis_imp_decl(_dm_ds_mon)
`uvm_analysis_imp_decl(_dm_lclk_mon)

// Assembles MBCLK input items (Demapper_MBRX_MB_sequence_item) every MBCLK cycle
// via a coalesced NBA event (->> mb_ev) and forwards LCLK output items
// (Demapper_MBRX_LCLK_sequence_item) every LCLK cycle to Demapper_MBRX_scoreboard/coverage.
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

  // Staged MBCLK sequencer inputs
  logic       cur_rst_n     = 1'b0,   next_rst_n     = 1'b0;
  logic [4:0] cur_state     = _RESET, next_state     = _RESET;
  logic       cur_width_upd = 1'b0,   next_width_upd = 1'b0;

  // Cached Post-NBA MBCLK monitor samples (edge k)
  logic                            mon_valid_detected = 1'b0;
  logic [WIDTH_DEGRADE_LENGTH-1:0] mon_width_deg_reg  = All_Lanes;
  logic                            mon_deser_done     = 1'b0;
  logic                            mon_dete_succ      = 1'b0;
  logic                            mon_valid_frm_err  = 1'b0;
  logic [W_D_SIZE-1:0]             mon_ip_bytes       = '0;

  // Coalesced MBCLK NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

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

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_dm_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n = t.RST_n;
    next_state = t.LTSM_State;
  endfunction

  virtual function void write_dm_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    next_width_upd = t.Width_Degrade_Update;
  endfunction

  virtual function void write_dm_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_valid_detected = t.Valid_Detected;
    schedule_mb_step();
  endfunction

  virtual function void write_dm_vc_mon(valid_checker_mbrx_VC_sequence_item t);
    if (t == null) return;
    mon_width_deg_reg = t.width_degrade;
    mon_deser_done    = t.seq_done;
    mon_dete_succ     = t.chunk_error_free;
    mon_valid_frm_err = t.chunk_errored;
    schedule_mb_step();
  endfunction

  virtual function void write_dm_ds_mon(all_lanes_deserializers_mbrx_sequence_item t);
    if (t == null) return;
    mon_ip_bytes = t.All_Lanes;
    schedule_mb_step();
  endfunction

  virtual function void write_dm_lclk_mon(Demapper_MBRX_LCLK_sequence_item t);
    Demapper_MBRX_LCLK_sequence_item out_item;
    if (t == null) return;
    out_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("dm_lclk_asm_item");
    out_item.l_rst_n    = t.l_rst_n;
    out_item.mb_rx_done = t.mb_rx_done;
    out_item.pl_data    = t.pl_data;
    out_item.pl_valid   = t.pl_valid;
    out_item.pl_error   = t.pl_error;
    out_item.o_empty    = t.o_empty;
    lclk_asm_aport.write(out_item);
  endfunction

  protected function void emit_mb_cycle();
    Demapper_MBRX_MB_sequence_item item = Demapper_MBRX_MB_sequence_item::type_id::create("dm_mb_asm_item");

    item.r_rst_n              = cur_rst_n;
    item.ip_bytes             = mon_ip_bytes;
    item.valid_detected       = mon_valid_detected;
    item.width_degrade_update = cur_width_upd;
    item.width_degrade        = mon_width_deg_reg;
    item.valid_frame_err      = mon_valid_frm_err;
    item.dete_succ            = mon_dete_succ;
    item.deser_done           = mon_deser_done;
    item.ltsm_state           = LTSM_states'(cur_state);
    item.o_full               = 1'b0;

    mb_asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n     = next_rst_n;
    cur_state     = next_state;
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

`endif // MBRX_DEMAPPER_TLM_ASSEMBLER_SVH
