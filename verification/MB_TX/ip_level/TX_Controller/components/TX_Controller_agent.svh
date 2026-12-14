`ifndef TX_CONTROLLER_AGENT_SVH
`define TX_CONTROLLER_AGENT_SVH

class TX_Controller_agent extends uvm_agent;
  `uvm_component_utils(TX_Controller_agent)

  TX_Controller_sequencer seqr;
  TX_Controller_driver drv;
  TX_Controller_monitor mon;

  TX_Controller_agt_cfg_obj cfg;
  TX_Controller_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(TX_Controller_mon_sequence_item) agt_aport;

  function new(string name = "TX_Controller_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(TX_Controller_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TX_CONTROLLER_AGENT", "TX_Controller_cfg_obj not found in config_db for TX_Controller_agent")

    drv_mon_cfg = TX_Controller_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.TX_Controller_vif = cfg.TX_Controller_vif;
    drv_mon_cfg.VALTRAIN_Generator_bfm_vif = cfg.VALTRAIN_Generator_bfm_vif;
    drv_mon_cfg.Byte_Mapper_bfm_vif = cfg.Byte_Mapper_bfm_vif;
    drv_mon_cfg.PerLaneID_Generator_bfm_vif = cfg.PerLaneID_Generator_bfm_vif;

    uvm_config_db#(TX_Controller_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = TX_Controller_sequencer::type_id::create("seqr", this);
      drv = TX_Controller_driver::type_id::create("drv", this);
    end

    mon = TX_Controller_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
      mon.mon_aport.connect(seqr.mon_analysis_fifo.analysis_export);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // TX_CONTROLLER_AGENT_SVH
