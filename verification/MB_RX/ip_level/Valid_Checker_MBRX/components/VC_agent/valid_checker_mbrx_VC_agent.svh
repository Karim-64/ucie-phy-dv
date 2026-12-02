`ifndef VALID_CHECKER_MBRX_VC_AGENT_SVH
`define VALID_CHECKER_MBRX_VC_AGENT_SVH

class valid_checker_mbrx_VC_agent extends uvm_agent;
  `uvm_component_utils(valid_checker_mbrx_VC_agent)

  valid_checker_mbrx_VC_sequencer seqr;
  valid_checker_mbrx_VC_driver drv;
  valid_checker_mbrx_VC_monitor mon;

  valid_checker_mbrx_VC_agt_cfg_obj cfg;
  valid_checker_mbrx_VC_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(valid_checker_mbrx_VC_sequence_item) agt_aport;

  function new(string name = "valid_checker_mbrx_VC_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(valid_checker_mbrx_VC_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALID_CHECKER_MBRX_VC_AGENT", "valid_checker_mbrx_VC_agt_cfg_obj not found in config_db for valid_checker_mbrx_VC_agent")

    drv_mon_cfg = valid_checker_mbrx_VC_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.valid_checker_mbrx_vif = cfg.valid_checker_mbrx_vif;

    uvm_config_db#(valid_checker_mbrx_VC_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = valid_checker_mbrx_VC_sequencer::type_id::create("seqr", this);
      drv = valid_checker_mbrx_VC_driver::type_id::create("drv", this);
    end

    mon = valid_checker_mbrx_VC_monitor::type_id::create("mon", this);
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

`endif // VALID_CHECKER_MBRX_VC_AGENT_SVH
