`ifndef MBRX_TOP_ERR_THRESH_AGENT_SVH
`define MBRX_TOP_ERR_THRESH_AGENT_SVH

// ACTIVE (not reactive) LCLK agent: drives Error_Threshold, monitors faulty_lanes.
class mbrx_top_err_thresh_agent extends uvm_agent;
  `uvm_component_utils(mbrx_top_err_thresh_agent)

  mbrx_top_err_thresh_agt_cfg_obj     cfg;
  mbrx_top_err_thresh_drv_mon_cfg_obj drv_mon_cfg;

  mbrx_top_err_thresh_sequencer seqr;
  mbrx_top_err_thresh_driver    drv;
  mbrx_top_err_thresh_monitor   mon;

  uvm_analysis_port #(mbrx_top_err_thresh_seq_item) agt_aport;
  uvm_analysis_port #(mbrx_top_err_thresh_seq_item) seqr_aport;

  function new(string name = "mbrx_top_err_thresh_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_err_thresh_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_err_thresh_agt_cfg_obj not found in config_db")

    drv_mon_cfg = mbrx_top_err_thresh_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.err_thresh_vif = cfg.err_thresh_vif;
    uvm_config_db#(mbrx_top_err_thresh_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    agt_aport  = new("agt_aport", this);
    seqr_aport = new("seqr_aport", this);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = mbrx_top_err_thresh_sequencer::type_id::create("seqr", this);
      drv  = mbrx_top_err_thresh_driver::type_id::create("drv", this);
    end
    if (cfg.has_monitor) begin
      mon = mbrx_top_err_thresh_monitor::type_id::create("mon", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(seqr_aport);
      if (cfg.has_monitor)
        seqr.seqr_aport.connect(mon.mon_aimp);
    end
    if (cfg.has_monitor) begin
      mon.mon_aport.connect(agt_aport);
    end
  endfunction
endclass

`endif // MBRX_TOP_ERR_THRESH_AGENT_SVH
