`ifndef MBRX_TOP_ERR_THRESH_MONITOR_SVH
`define MBRX_TOP_ERR_THRESH_MONITOR_SVH

class mbrx_top_err_thresh_monitor extends uvm_monitor;
  `uvm_component_utils(mbrx_top_err_thresh_monitor)

  mbrx_top_err_thresh_drv_mon_cfg_obj cfg;
  mbrx_top_err_thresh_seq_item        seq_item;
  mbrx_top_err_thresh_seq_item        seqr_item;
  mbrx_top_err_thresh_seq_item        pending_seqr_item;
  event                               seqr_upd_ev;
  event                               nba_done;

  uvm_analysis_imp  #(mbrx_top_err_thresh_seq_item, mbrx_top_err_thresh_monitor) mon_aimp;
  uvm_analysis_port #(mbrx_top_err_thresh_seq_item)                              mon_aport;

  function new(string name = "mbrx_top_err_thresh_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_err_thresh_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_err_thresh_drv_mon_cfg_obj not found in config_db")
    mon_aimp  = new("mon_aimp", this);
    mon_aport = new("mon_aport", this);
  endfunction

  // Same-Cycle Reactive UVM Pattern: stage handle & commit in NBA region via ->> seqr_upd_ev
  // (prevents Active-region race with @(mon_cb) and avoids QuestaSim 2021.1 SIGSEGV on handle NBA <=)
  virtual function void write(mbrx_top_err_thresh_seq_item t);
    mbrx_top_err_thresh_seq_item tmp = mbrx_top_err_thresh_seq_item::type_id::create("seqr_item");
    tmp.Error_Threshold = t.Error_Threshold;
    pending_seqr_item = tmp;
    ->> seqr_upd_ev;
  endfunction

  // Same-Cycle Reactive UVM Pattern: ->> nba_done / @(nba_done) broadcasts in Post-NBA of edge k (before Re-NBA)
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    fork
      forever begin
        @(seqr_upd_ev);
        seqr_item = pending_seqr_item;
      end
    join_none
    forever begin
      seq_item = mbrx_top_err_thresh_seq_item::type_id::create("seq_item");
      @(cfg.err_thresh_vif.mon_cb);
      if (seqr_item != null)
        seq_item.Error_Threshold <= seqr_item.Error_Threshold;
      else
        seq_item.Error_Threshold <= cfg.err_thresh_vif.mon_cb.Error_Threshold;
      seq_item.faulty_lanes <= cfg.err_thresh_vif.mon_cb.faulty_lanes;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_ERR_THRESH_MONITOR_SVH
