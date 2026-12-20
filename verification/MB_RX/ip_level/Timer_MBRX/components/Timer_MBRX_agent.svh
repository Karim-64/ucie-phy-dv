`ifndef TIMER_MBRX_AGENT_SVH
`define TIMER_MBRX_AGENT_SVH

class Timer_MBRX_agent extends uvm_agent;
  `uvm_component_utils(Timer_MBRX_agent)

  Timer_MBRX_sequencer seqr;
  Timer_MBRX_driver drv;
  Timer_MBRX_monitor mon;

  Timer_MBRX_agt_cfg_obj cfg;
  Timer_MBRX_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(Timer_MBRX_sequence_item) agt_aport;

  function new(string name = "Timer_MBRX_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Timer_MBRX_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TIMER_MBRX_AGENT", "Timer_MBRX_cfg_obj not found in config_db for Timer_MBRX_agent")

    drv_mon_cfg = Timer_MBRX_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Timer_MBRX_vif = cfg.Timer_MBRX_vif;

    uvm_config_db#(Timer_MBRX_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = Timer_MBRX_sequencer::type_id::create("seqr", this);
      drv = Timer_MBRX_driver::type_id::create("drv", this);
    end

    mon = Timer_MBRX_monitor::type_id::create("mon", this);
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

`endif // TIMER_MBRX_AGENT_SVH
