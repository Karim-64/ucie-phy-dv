`ifndef FIFO_SBTX_AGENT_SVH
`define FIFO_SBTX_AGENT_SVH

class FIFO_SBTX_agent extends uvm_agent;
  `uvm_component_utils(FIFO_SBTX_agent)

  FIFO_SBTX_sequencer seqr;
  FIFO_SBTX_driver drv;
  FIFO_SBTX_monitor mon;

  FIFO_SBTX_agt_cfg_obj cfg;
  FIFO_SBTX_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(FIFO_SBTX_sequence_item) agt_aport;

  function new(string name = "FIFO_SBTX_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(FIFO_SBTX_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FIFO_SBTX_AGENT", "FIFO_SBTX_cfg_obj not found in config_db for FIFO_SBTX_agent")

    drv_mon_cfg = FIFO_SBTX_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.FIFO_SBTX_vif = cfg.FIFO_SBTX_vif;

    uvm_config_db#(FIFO_SBTX_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = FIFO_SBTX_sequencer::type_id::create("seqr", this);
      drv = FIFO_SBTX_driver::type_id::create("drv", this);
    end

    mon = FIFO_SBTX_monitor::type_id::create("mon", this);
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

`endif // FIFO_SBTX_AGENT_SVH
