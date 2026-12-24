`ifndef DATA_SYNC_RA_MBRX__SLOW_AGENT_SVH
`define DATA_SYNC_RA_MBRX__SLOW_AGENT_SVH

class data_sync_ra_mbrx_slow_agent extends uvm_agent;
  `uvm_component_utils(data_sync_ra_mbrx_slow_agent)

  data_sync_ra_mbrx_sequencer seqr;
  data_sync_ra_mbrx_slow_driver drv;
  data_sync_ra_mbrx_slow_monitor mon;

  data_sync_ra_mbrx_agt_cfg_obj cfg;
  data_sync_ra_mbrx_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(data_sync_ra_mbrx_sequence_item) agt_aport;

  function new(string name = "data_sync_ra_mbrx_slow_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(data_sync_ra_mbrx_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DATA_SYNC_RA_MBRX_AGENT", "data_sync_ra_mbrx_cfg_obj not found in config_db for data_sync_ra_mbrx_slow_agent")

    drv_mon_cfg = data_sync_ra_mbrx_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.data_sync_ra_mbrx_vif = cfg.data_sync_ra_mbrx_vif;

    uvm_config_db#(data_sync_ra_mbrx_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = data_sync_ra_mbrx_sequencer::type_id::create("seqr", this);
      drv = data_sync_ra_mbrx_slow_driver::type_id::create("drv", this);
    end

    mon = data_sync_ra_mbrx_slow_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
      mon.mon_aport.connect(seqr.seqr_aexport);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // DATA_SYNC_RA_MBRX__SLOW_AGENT_SVH
