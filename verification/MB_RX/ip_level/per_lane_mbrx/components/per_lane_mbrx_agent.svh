`ifndef PER_LANE_MBRX_AGENT_SVH
`define PER_LANE_MBRX_AGENT_SVH

class per_lane_mbrx_agent extends uvm_agent;
  `uvm_component_utils(per_lane_mbrx_agent)

  per_lane_mbrx_sequencer seqr;
  per_lane_mbrx_driver drv;
  per_lane_mbrx_monitor mon;

  per_lane_mbrx_agt_cfg_obj cfg;
  per_lane_mbrx_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(per_lane_mbrx_sequence_item) agt_aport;

  function new(string name = "per_lane_mbrx_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(per_lane_mbrx_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PER_LANE_MBRX_AGENT", "per_lane_mbrx_cfg_obj not found in config_db for per_lane_mbrx_agent")

    drv_mon_cfg = per_lane_mbrx_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.per_lane_mbrx_vif = cfg.per_lane_mbrx_vif;

    uvm_config_db#(per_lane_mbrx_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = per_lane_mbrx_sequencer::type_id::create("seqr", this);
      drv = per_lane_mbrx_driver::type_id::create("drv", this);
    end

    mon = per_lane_mbrx_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // PER_LANE_MBRX_AGENT_SVH
