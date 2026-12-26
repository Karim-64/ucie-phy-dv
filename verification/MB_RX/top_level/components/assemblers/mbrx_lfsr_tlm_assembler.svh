`ifndef MBRX_LFSR_TLM_ASSEMBLER_SVH
`define MBRX_LFSR_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_lf_en_seqr)
`uvm_analysis_imp_decl(_lf_pl_seqr)
`uvm_analysis_imp_decl(_lf_en_mon)
`uvm_analysis_imp_decl(_lf_lf_mon)

// Assembles All_Lanes_LFSR_MBRX_sequence_item every MBCLK cycle using a single
// coalesced NBA event (->> mb_ev) matching mbrx_top_in_tlm_assembler's pattern.
//   - Inputs : en_gen_seqr (RST_n, Opcode_Synch), per_lane_seqr (Data_In = RD_P),
//              en_gen_mon (EN = Descr_EN, SEL_3 = LFSR_SEL)
//   - Outputs: lfsr_mon (Data_Out = Descr_Data_Lanes)
class mbrx_lfsr_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_lfsr_tlm_assembler)

  uvm_analysis_imp_lf_en_seqr #(Enable_Generator_MBRX_sequence_item, mbrx_lfsr_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_lf_pl_seqr #(per_lane_mbrx_sequence_item,         mbrx_lfsr_tlm_assembler) pl_seqr_imp;
  uvm_analysis_imp_lf_en_mon  #(Enable_Generator_MBRX_sequence_item, mbrx_lfsr_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_lf_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,   mbrx_lfsr_tlm_assembler) lf_mon_imp;

  uvm_analysis_port #(All_Lanes_LFSR_MBRX_sequence_item) asm_aport;

  // Staged sequencer inputs
  logic                 cur_rst_n   = 1'b0,   next_rst_n   = 1'b0;
  logic [4:0]           cur_state   = _RESET, next_state   = _RESET;
  logic [NUM_LANES-1:0] cur_data_in = '0,     next_data_in = '0;

  // Cached Post-NBA monitor samples (edge k)
  logic                 mon_en       = 1'b0;
  logic                 mon_sel_3    = 1'b0;
  logic [NUM_LANES-1:0] mon_data_out = '0;

  // Coalesced NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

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

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_lf_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n = t.RST_n;
    next_state = t.LTSM_State;
  endfunction

  virtual function void write_lf_pl_seqr(per_lane_mbrx_sequence_item t);
    if (t == null) return;
    next_data_in = t.Compare_ip;
  endfunction

  virtual function void write_lf_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_en    = t.Descr_EN;
    mon_sel_3 = t.LFSR_SEL;
    schedule_mb_step();
  endfunction

  virtual function void write_lf_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    if (t == null) return;
    mon_data_out = t.Data_Out;
    schedule_mb_step();
  endfunction

  protected function void emit_mb_cycle();
    All_Lanes_LFSR_MBRX_sequence_item item = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("lf_asm_item");

    item.RST_n        = cur_rst_n;
    item.Opcode_Synch = All_Lanes_LFSR_MBRX_pkg::LTSM_states'(cur_state);
    item.EN           = mon_en;
    item.Data_In      = cur_data_in;
    item.SEL_3        = mon_sel_3;
    item.Data_Out     = mon_data_out;

    asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n   = next_rst_n;
    cur_state   = next_state;
    cur_data_in = next_data_in;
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

`endif // MBRX_LFSR_TLM_ASSEMBLER_SVH
