`ifndef MBRX_TOP_DATA_SYNC_RA_REACTIVE_AGENT_SVH
`define MBRX_TOP_DATA_SYNC_RA_REACTIVE_AGENT_SVH

// REACTIVE LCLK agent (monitor + sequencer, NO driver) wrapping the reused
// data_sync_ra_mbrx_slow_monitor and data_sync_ra_mbrx_sequencer for Data_Sync_RA_U0.
class mbrx_top_data_sync_ra_reactive_agent extends uvm_agent;
  `uvm_component_utils(mbrx_top_data_sync_ra_reactive_agent)

  data_sync_ra_mbrx_agt_cfg_obj     cfg;
  data_sync_ra_mbrx_drv_mon_cfg_obj drv_mon_cfg;

  data_sync_ra_mbrx_slow_monitor mon;
  data_sync_ra_mbrx_sequencer    seqr;

  uvm_analysis_port #(data_sync_ra_mbrx_sequence_item) agt_aport;

  function new(string name = "mbrx_top_data_sync_ra_reactive_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(data_sync_ra_mbrx_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "data_sync_ra_mbrx_agt_cfg_obj not found in config_db")

    drv_mon_cfg = data_sync_ra_mbrx_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.data_sync_ra_mbrx_vif = cfg.data_sync_ra_mbrx_vif;
    uvm_config_db#(data_sync_ra_mbrx_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    agt_aport = new("agt_aport", this);
    mon       = data_sync_ra_mbrx_slow_monitor::type_id::create("mon", this);
    seqr      = data_sync_ra_mbrx_sequencer::type_id::create("seqr", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.mon_aport.connect(seqr.seqr_aexport);
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // MBRX_TOP_DATA_SYNC_RA_REACTIVE_AGENT_SVH
