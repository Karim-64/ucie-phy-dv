`ifndef ALL_LANES_LFSR_MBRX_AGENT_SVH
`define ALL_LANES_LFSR_MBRX_AGENT_SVH

class All_Lanes_LFSR_MBRX_agent extends uvm_agent;
  `uvm_component_utils(All_Lanes_LFSR_MBRX_agent)

  All_Lanes_LFSR_MBRX_sequencer seqr;
  All_Lanes_LFSR_MBRX_driver drv;
  All_Lanes_LFSR_MBRX_monitor mon;

  All_Lanes_LFSR_MBRX_agt_cfg_obj cfg;
  All_Lanes_LFSR_MBRX_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(All_Lanes_LFSR_MBRX_sequence_item) agt_aport;

  function new(string name = "All_Lanes_LFSR_MBRX_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(All_Lanes_LFSR_MBRX_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_LFSR_MBRX_AGENT", "All_Lanes_LFSR_MBRX_cfg_obj not found in config_db for All_Lanes_LFSR_MBRX_agent")

    drv_mon_cfg = All_Lanes_LFSR_MBRX_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.All_Lanes_LFSR_MBRX_vif = cfg.All_Lanes_LFSR_MBRX_vif;

    uvm_config_db#(All_Lanes_LFSR_MBRX_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = All_Lanes_LFSR_MBRX_sequencer::type_id::create("seqr", this);
      drv = All_Lanes_LFSR_MBRX_driver::type_id::create("drv", this);
    end

    mon = All_Lanes_LFSR_MBRX_monitor::type_id::create("mon", this);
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

`endif // ALL_LANES_LFSR_MBRX_AGENT_SVH
