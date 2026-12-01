`ifndef FSM_SBTX_AGENT_SVH
`define FSM_SBTX_AGENT_SVH

class fsm_sbtx_agent extends uvm_agent;
  `uvm_component_utils(fsm_sbtx_agent)

  fsm_sbtx_sequencer seqr;
  fsm_sbtx_driver drv;
  fsm_sbtx_monitor mon;

  fsm_sbtx_agt_cfg_obj cfg;
  fsm_sbtx_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(fsm_sbtx_sequence_item) agt_aport;

  function new(string name = "fsm_sbtx_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(fsm_sbtx_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FSM_SBTX_AGENT", "fsm_sbtx_cfg_obj not found in config_db for fsm_sbtx_agent")

    drv_mon_cfg = fsm_sbtx_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.fsm_sbtx_vif = cfg.fsm_sbtx_vif;
    drv_mon_cfg.fifo_bfm_vif = cfg.fifo_bfm_vif;

    uvm_config_db#(fsm_sbtx_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = fsm_sbtx_sequencer::type_id::create("seqr", this);
      seqr.vif      = cfg.fsm_sbtx_vif;
      seqr.fifo_vif = cfg.fifo_bfm_vif;
      drv = fsm_sbtx_driver::type_id::create("drv", this);
    end

    mon = fsm_sbtx_monitor::type_id::create("mon", this);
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

`endif // FSM_SBTX_AGENT_SVH
