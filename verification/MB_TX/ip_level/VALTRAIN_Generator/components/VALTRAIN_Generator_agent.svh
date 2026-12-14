`ifndef VALTRAIN_GENERATOR_AGENT_SVH
`define VALTRAIN_GENERATOR_AGENT_SVH

class VALTRAIN_Generator_agent extends uvm_agent;
  `uvm_component_utils(VALTRAIN_Generator_agent)

  VALTRAIN_Generator_sequencer seqr;
  VALTRAIN_Generator_driver drv;
  VALTRAIN_Generator_monitor mon;

  VALTRAIN_Generator_agt_cfg_obj cfg;
  VALTRAIN_Generator_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(VALTRAIN_Generator_sequence_item) agt_aport;

  function new(string name = "VALTRAIN_Generator_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(VALTRAIN_Generator_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALTRAIN_GENERATOR_AGENT", "VALTRAIN_Generator_cfg_obj not found in config_db for VALTRAIN_Generator_agent")

    drv_mon_cfg = VALTRAIN_Generator_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.VALTRAIN_Generator_vif = cfg.VALTRAIN_Generator_vif;

    uvm_config_db#(VALTRAIN_Generator_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = VALTRAIN_Generator_sequencer::type_id::create("seqr", this);
      drv = VALTRAIN_Generator_driver::type_id::create("drv", this);
    end

    mon = VALTRAIN_Generator_monitor::type_id::create("mon", this);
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

`endif // VALTRAIN_GENERATOR_AGENT_SVH
