`ifndef MBRX_TOP_PER_LANE_SC_MONITOR_SVH
`define MBRX_TOP_PER_LANE_SC_MONITOR_SVH

`uvm_analysis_imp_decl(_pl_sc_mon)

// Top-level factory override for per_lane_mbrx_monitor applying the
// Same-Cycle Reactive UVM Monitor Pattern without editing ip_level/:
//   - Dedicated sc_mon_aimp updates sc_seqr_item <= tmp (NBA, avoids base non-virtual write race)
//   - Replaces #1step with ->> nba_done; @(nba_done); mon_aport.write(seq_item)
class mbrx_top_per_lane_sc_monitor extends per_lane_mbrx_monitor;
  `uvm_component_utils(mbrx_top_per_lane_sc_monitor)

  per_lane_mbrx_sequence_item sc_seqr_item;
  per_lane_mbrx_sequence_item pending_seqr_item;
  event                       seqr_upd_ev;
  event                       nba_done;
  uvm_analysis_imp_pl_sc_mon #(per_lane_mbrx_sequence_item, mbrx_top_per_lane_sc_monitor) sc_mon_aimp;

  function new(string name = "mbrx_top_per_lane_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sc_mon_aimp = new("sc_mon_aimp", this);
  endfunction

  virtual function void write_pl_sc_mon(per_lane_mbrx_sequence_item t);
    per_lane_mbrx_sequence_item tmp = per_lane_mbrx_sequence_item::type_id::create("sc_seqr_item");
    tmp.RST_n                = t.RST_n;
    tmp.Width_Degrade_Update = t.Width_Degrade_Update;
    tmp.Width_Degrade        = t.Width_Degrade;
    tmp.LTSM_State           = t.LTSM_State;
    tmp.Lanes_IDs            = t.Lanes_IDs;
    tmp.LFSR_Pattern         = t.LFSR_Pattern;
    tmp.Compare_ip           = t.Compare_ip;
    tmp.Error_Threshold      = t.Error_Threshold;
    tmp.Comparison_Type      = t.Comparison_Type;
    tmp.Comparison_EN        = t.Comparison_EN;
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
      seq_item = per_lane_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.per_lane_mbrx_vif.mon_cb);
      if (sc_seqr_item != null) begin
        seq_item.RST_n                <= sc_seqr_item.RST_n;
        seq_item.Width_Degrade_Update <= sc_seqr_item.Width_Degrade_Update;
        seq_item.Width_Degrade        <= sc_seqr_item.Width_Degrade;
        seq_item.LTSM_State           <= sc_seqr_item.LTSM_State;
        seq_item.Lanes_IDs            <= sc_seqr_item.Lanes_IDs;
        seq_item.LFSR_Pattern         <= sc_seqr_item.LFSR_Pattern;
        seq_item.Compare_ip           <= sc_seqr_item.Compare_ip;
        seq_item.Error_Threshold      <= sc_seqr_item.Error_Threshold;
        seq_item.Comparison_Type      <= sc_seqr_item.Comparison_Type;
        seq_item.Comparison_EN        <= sc_seqr_item.Comparison_EN;
      end
      seq_item.Comparison_Done <= cfg.per_lane_mbrx_vif.mon_cb.Comparison_Done;
      seq_item.Faulty_Lanes    <= cfg.per_lane_mbrx_vif.mon_cb.Faulty_Lanes;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_PER_LANE_SC_MONITOR_SVH
