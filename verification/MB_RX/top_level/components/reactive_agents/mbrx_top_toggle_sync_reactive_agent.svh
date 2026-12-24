`ifndef MBRX_TOP_TOGGLE_SYNC_REACTIVE_AGENT_SVH
`define MBRX_TOP_TOGGLE_SYNC_REACTIVE_AGENT_SVH

// REACTIVE LCLK agent (monitor + sequencer, NO driver) wrapping the reused
// toggle_synchronizer_slow_monitor. Instantiated twice: U0 (VFE) and U1 (Detec_Succ).
class mbrx_top_toggle_sync_reactive_agent extends uvm_agent;
  `uvm_component_utils(mbrx_top_toggle_sync_reactive_agent)

  toggle_synchronizer_slow_agt_cfg_obj     cfg;
  toggle_synchronizer_slow_drv_mon_cfg_obj drv_mon_cfg;

  toggle_synchronizer_slow_monitor         mon;
  mbrx_top_toggle_sync_reactive_sequencer  seqr;

  uvm_analysis_port #(toggle_synchronizer_slow_sequence_item) agt_aport;

  function new(string name = "mbrx_top_toggle_sync_reactive_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(toggle_synchronizer_slow_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "toggle_synchronizer_slow_agt_cfg_obj not found in config_db")

    drv_mon_cfg = toggle_synchronizer_slow_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.toggle_synchronizer_slow_vif = cfg.toggle_synchronizer_slow_vif;
    uvm_config_db#(toggle_synchronizer_slow_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    agt_aport = new("agt_aport", this);
    mon       = toggle_synchronizer_slow_monitor::type_id::create("mon", this);
    seqr      = mbrx_top_toggle_sync_reactive_sequencer::type_id::create("seqr", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.mon_aport.connect(seqr.seqr_aexport);
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // MBRX_TOP_TOGGLE_SYNC_REACTIVE_AGENT_SVH
