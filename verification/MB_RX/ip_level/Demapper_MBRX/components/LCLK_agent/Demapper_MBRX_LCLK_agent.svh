`ifndef DEMAPPER_MBRX_LCLK_AGENT_SVH
`define DEMAPPER_MBRX_LCLK_AGENT_SVH

class Demapper_MBRX_LCLK_agent extends uvm_agent;
  `uvm_component_utils(Demapper_MBRX_LCLK_agent)

  Demapper_MBRX_LCLK_sequencer seqr;
  Demapper_MBRX_LCLK_driver drv;
  Demapper_MBRX_LCLK_monitor mon;

  Demapper_MBRX_LCLK_agt_cfg_obj cfg;
  Demapper_MBRX_LCLK_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(Demapper_MBRX_LCLK_sequence_item) agt_aport;

  function new(string name = "Demapper_MBRX_LCLK_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Demapper_MBRX_LCLK_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_LCLK_AGENT", "Demapper_MBRX_LCLK_agt_cfg_obj not found in config_db for Demapper_MBRX_LCLK_agent")

    drv_mon_cfg = Demapper_MBRX_LCLK_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Demapper_MBRX_vif = cfg.Demapper_MBRX_vif;

    uvm_config_db#(Demapper_MBRX_LCLK_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = Demapper_MBRX_LCLK_sequencer::type_id::create("seqr", this);
      drv = Demapper_MBRX_LCLK_driver::type_id::create("drv", this);
    end

    mon = Demapper_MBRX_LCLK_monitor::type_id::create("mon", this);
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

`endif // DEMAPPER_MBRX_LCLK_AGENT_SVH
