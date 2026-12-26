`ifndef MBRX_DESER_TLM_ASSEMBLER_SVH
`define MBRX_DESER_TLM_ASSEMBLER_SVH

`uvm_analysis_imp_decl(_ds_en_seqr)
`uvm_analysis_imp_decl(_ds_en_mon)
`uvm_analysis_imp_decl(_ds_lf_mon)
`uvm_analysis_imp_decl(_ds_ds_mon)

// Assembles all_lanes_deserializers_mbrx_sequence_item every MBCLK cycle using a single
// coalesced NBA event (->> mb_ev) matching mbrx_top_in_tlm_assembler's pattern.
//   - Inputs : en_gen_seqr (RST_n), en_gen_mon (Deserializer_EN1/2), lfsr_mon (Data_Lanes)
//   - Outputs: deser_mon (All_Lanes[127:0])
class mbrx_deser_tlm_assembler extends uvm_component;
  `uvm_component_utils(mbrx_deser_tlm_assembler)

  uvm_analysis_imp_ds_en_seqr #(Enable_Generator_MBRX_sequence_item,        mbrx_deser_tlm_assembler) en_seqr_imp;
  uvm_analysis_imp_ds_en_mon  #(Enable_Generator_MBRX_sequence_item,        mbrx_deser_tlm_assembler) en_mon_imp;
  uvm_analysis_imp_ds_lf_mon  #(All_Lanes_LFSR_MBRX_sequence_item,          mbrx_deser_tlm_assembler) lf_mon_imp;
  uvm_analysis_imp_ds_ds_mon  #(all_lanes_deserializers_mbrx_sequence_item, mbrx_deser_tlm_assembler) ds_mon_imp;

  uvm_analysis_port #(all_lanes_deserializers_mbrx_sequence_item) asm_aport;

  // Staged sequencer inputs
  logic cur_rst_n = 1'b0, next_rst_n = 1'b0;

  // Cached Post-NBA monitor samples (edge k)
  logic                 mon_deser_en1  = 1'b0;
  logic                 mon_deser_en2  = 1'b0;
  logic [NUM_LANES-1:0] mon_data_lanes = '0;
  logic [W_D_SIZE-1:0]  mon_all_lanes  = '0;

  // Coalesced NBA event barrier
  event mb_ev;
  bit   mb_ev_pending = 1'b0;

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

  protected function void schedule_mb_step();
    if (!mb_ev_pending) begin
      mb_ev_pending = 1'b1;
      ->> mb_ev;
    end
  endfunction

  virtual function void write_ds_en_seqr(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    next_rst_n = t.RST_n;
  endfunction

  virtual function void write_ds_en_mon(Enable_Generator_MBRX_sequence_item t);
    if (t == null) return;
    mon_deser_en1 = t.Deserializer_EN1;
    mon_deser_en2 = t.Deserializer_EN2;
    schedule_mb_step();
  endfunction

  virtual function void write_ds_lf_mon(All_Lanes_LFSR_MBRX_sequence_item t);
    if (t == null) return;
    mon_data_lanes = t.Data_Out;
    schedule_mb_step();
  endfunction

  virtual function void write_ds_ds_mon(all_lanes_deserializers_mbrx_sequence_item t);
    if (t == null) return;
    mon_all_lanes = t.All_Lanes;
    schedule_mb_step();
  endfunction

  protected function void emit_mb_cycle();
    all_lanes_deserializers_mbrx_sequence_item item = all_lanes_deserializers_mbrx_sequence_item::type_id::create("ds_asm_item");

    item.RST_n            = cur_rst_n;
    item.Deserializer_EN1 = mon_deser_en1;
    item.Deserializer_EN2 = mon_deser_en2;
    item.Data_Lanes       = mon_data_lanes;
    item.All_Lanes        = mon_all_lanes;

    asm_aport.write(item);

    // Advance staged sequencer inputs for next MBCLK edge
    cur_rst_n = next_rst_n;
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

`endif // MBRX_DESER_TLM_ASSEMBLER_SVH
