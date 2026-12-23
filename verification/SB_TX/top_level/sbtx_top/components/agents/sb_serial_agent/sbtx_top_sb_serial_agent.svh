`ifndef SBTX_TOP_SB_SERIAL_AGENT_SVH
`define SBTX_TOP_SB_SERIAL_AGENT_SVH

class sbtx_top_sb_serial_agent extends uvm_agent;
  `uvm_component_utils(sbtx_top_sb_serial_agent)

  sbtx_top_sb_serial_monitor mon;

  sbtx_top_sb_serial_agt_cfg_obj cfg;
  sbtx_top_sb_serial_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(sbtx_top_sb_serial_sequence_item) agt_aport;

  function new(string name = "sbtx_top_sb_serial_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(sbtx_top_sb_serial_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_SB_SERIAL_AGENT", "sbtx_top_sb_serial_agt_cfg_obj not found in config_db for sbtx_top_sb_serial_agent")

    drv_mon_cfg = sbtx_top_sb_serial_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.sbtx_top_vif = cfg.sbtx_top_vif;

    uvm_config_db#(sbtx_top_sb_serial_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    mon = sbtx_top_sb_serial_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // SBTX_TOP_SB_SERIAL_AGENT_SVH
