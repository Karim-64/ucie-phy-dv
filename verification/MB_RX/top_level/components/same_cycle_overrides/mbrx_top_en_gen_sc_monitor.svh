`ifndef MBRX_TOP_EN_GEN_SC_MONITOR_SVH
`define MBRX_TOP_EN_GEN_SC_MONITOR_SVH

`uvm_analysis_imp_decl(_eg_sc_mon)

// Top-level factory override for Enable_Generator_MBRX_monitor applying the
// Same-Cycle Reactive UVM Monitor Pattern without editing ip_level/:
//   - Dedicated sc_mon_aimp updates sc_seqr_item <= tmp (NBA, avoids base non-virtual write race)
//   - Replaces #1step with ->> nba_done; @(nba_done); mon_aport.write(seq_item)
class mbrx_top_en_gen_sc_monitor extends Enable_Generator_MBRX_monitor;
  `uvm_component_utils(mbrx_top_en_gen_sc_monitor)

  Enable_Generator_MBRX_sequence_item sc_seqr_item;
  Enable_Generator_MBRX_sequence_item pending_seqr_item;
  event                               seqr_upd_ev;
  event                               nba_done;
  uvm_analysis_imp_eg_sc_mon #(Enable_Generator_MBRX_sequence_item, mbrx_top_en_gen_sc_monitor) sc_mon_aimp;

  function new(string name = "mbrx_top_en_gen_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sc_mon_aimp = new("sc_mon_aimp", this);
  endfunction

  virtual function void write_eg_sc_mon(Enable_Generator_MBRX_sequence_item t);
    Enable_Generator_MBRX_sequence_item tmp = Enable_Generator_MBRX_sequence_item::type_id::create("sc_seqr_item");
    tmp.RST_n                = t.RST_n;
    tmp.LTSM_State           = t.LTSM_State;
    tmp.Width_Degrade        = t.Width_Degrade;
    tmp.Width_Degrade_Update = t.Width_Degrade_Update;
    tmp.Valid                = t.Valid;
    tmp.Comparison_Done      = t.Comparison_Done;
    tmp.Valid_Frame_Error    = t.Valid_Frame_Error;
    tmp.Detec_succ           = t.Detec_succ;
    tmp.Test_Resp            = t.Test_Resp;
    // Stage handle & commit in NBA region via ->> seqr_upd_ev (avoids QuestaSim 2021.1 SIGSEGV on handle NBA <=)
    pending_seqr_item = tmp;
    ->> seqr_upd_ev;
  endfunction

  virtual task run_phase(uvm_phase phase);
    fork
      forever begin
        @(seqr_upd_ev);
        sc_seqr_item = pending_seqr_item;
      end
    join_none
    forever begin
      seq_item = Enable_Generator_MBRX_sequence_item::type_id::create("seq_item");
      @(cfg.Enable_Generator_MBRX_vif.mon_cb);
      if (sc_seqr_item != null) begin
        seq_item.RST_n                <= sc_seqr_item.RST_n;
        seq_item.LTSM_State           <= sc_seqr_item.LTSM_State;
        seq_item.Width_Degrade        <= sc_seqr_item.Width_Degrade;
        seq_item.Width_Degrade_Update <= sc_seqr_item.Width_Degrade_Update;
        seq_item.Valid                <= sc_seqr_item.Valid;
        seq_item.Comparison_Done      <= sc_seqr_item.Comparison_Done;
        seq_item.Valid_Frame_Error    <= sc_seqr_item.Valid_Frame_Error;
        seq_item.Detec_succ           <= sc_seqr_item.Detec_succ;
        seq_item.Test_Resp            <= sc_seqr_item.Test_Resp;
      end
      seq_item.Vchk_EN            <= cfg.Enable_Generator_MBRX_vif.mon_cb.Vchk_EN;
      seq_item.Descr_EN           <= cfg.Enable_Generator_MBRX_vif.mon_cb.Descr_EN;
      seq_item.Deserializer_EN1   <= cfg.Enable_Generator_MBRX_vif.mon_cb.Deserializer_EN1;
      seq_item.Deserializer_EN2   <= cfg.Enable_Generator_MBRX_vif.mon_cb.Deserializer_EN2;
      seq_item.Data_Comparator_EN <= cfg.Enable_Generator_MBRX_vif.mon_cb.Data_Comparator_EN;
      seq_item.Valid_Detected     <= cfg.Enable_Generator_MBRX_vif.mon_cb.Valid_Detected;
      seq_item.Comparison_Type    <= cfg.Enable_Generator_MBRX_vif.mon_cb.Comparison_Type;
      seq_item.LFSR_SEL           <= cfg.Enable_Generator_MBRX_vif.mon_cb.LFSR_SEL;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_EN_GEN_SC_MONITOR_SVH
