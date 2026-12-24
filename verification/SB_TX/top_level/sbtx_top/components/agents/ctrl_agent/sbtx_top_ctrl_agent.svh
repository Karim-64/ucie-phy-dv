`ifndef SBTX_TOP_CTRL_AGENT_SVH
`define SBTX_TOP_CTRL_AGENT_SVH

class sbtx_top_ctrl_agent extends uvm_agent;
  `uvm_component_utils(sbtx_top_ctrl_agent)

  sbtx_top_ctrl_sequencer seqr;
  sbtx_top_ctrl_driver drv;
  sbtx_top_ctrl_monitor mon;

  sbtx_top_ctrl_agt_cfg_obj cfg;
  sbtx_top_ctrl_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(sbtx_top_ctrl_sequence_item) agt_aport;
  uvm_analysis_port#(sbtx_top_ctrl_sequence_item) agt_seqr_aport;

  function new(string name = "sbtx_top_ctrl_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(sbtx_top_ctrl_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_CTRL_AGENT", "sbtx_top_ctrl_agt_cfg_obj not found in config_db for sbtx_top_ctrl_agent")

    drv_mon_cfg = sbtx_top_ctrl_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.sbtx_top_vif = cfg.sbtx_top_vif;

    uvm_config_db#(sbtx_top_ctrl_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = sbtx_top_ctrl_sequencer::type_id::create("seqr", this);
      drv = sbtx_top_ctrl_driver::type_id::create("drv", this);
    end

    mon = sbtx_top_ctrl_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
    agt_seqr_aport = new("agt_seqr_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
      seqr.seqr_aport.connect(agt_seqr_aport);
      mon.mon_aport.connect(seqr.seqr_aexport);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // SBTX_TOP_CTRL_AGENT_SVH
