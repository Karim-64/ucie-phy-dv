`ifndef TOGGLE_SYNCHRONIZER_FAST_AGENT_SVH
`define TOGGLE_SYNCHRONIZER_FAST_AGENT_SVH

class toggle_synchronizer_fast_agent extends uvm_agent;
  `uvm_component_utils(toggle_synchronizer_fast_agent)

  toggle_synchronizer_fast_sequencer seqr;
  toggle_synchronizer_fast_driver drv;
  toggle_synchronizer_fast_monitor mon;

  toggle_synchronizer_fast_agt_cfg_obj cfg;
  toggle_synchronizer_fast_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(toggle_synchronizer_fast_sequence_item) agt_aport;

  function new(string name = "toggle_synchronizer_fast_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(toggle_synchronizer_fast_agt_cfg_obj)::get(this, "", "fast_cfg", cfg))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_fast_AGENT", "toggle_synchronizer_fast_cfg_obj not found in config_db for toggle_synchronizer_fast_agent")

    drv_mon_cfg = toggle_synchronizer_fast_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.toggle_synchronizer_fast_vif = cfg.toggle_synchronizer_fast_vif;

    uvm_config_db#(toggle_synchronizer_fast_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = toggle_synchronizer_fast_sequencer::type_id::create("seqr", this);
      drv = toggle_synchronizer_fast_driver::type_id::create("drv", this);
    end

    mon = toggle_synchronizer_fast_monitor::type_id::create("mon", this);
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

`endif // TOGGLE_SYNCHRONIZER_FAST_AGENT_SVH
