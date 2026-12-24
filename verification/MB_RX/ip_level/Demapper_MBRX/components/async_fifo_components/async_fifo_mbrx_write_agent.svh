`ifndef ASYNC_FIFO_MBRX_WRITE_AGENT_SVH
`define ASYNC_FIFO_MBRX_WRITE_AGENT_SVH

class async_fifo_mbrx_write_agent extends uvm_agent;
  `uvm_component_utils(async_fifo_mbrx_write_agent)

  async_fifo_mbrx_write_sequencer seqr;
  async_fifo_mbrx_write_driver    drv;
  async_fifo_mbrx_write_monitor   mon;

  async_fifo_mbrx_agt_cfg_obj     cfg;
  async_fifo_mbrx_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(async_fifo_mbrx_sequence_item) agt_aport;

  function new(string name = "async_fifo_mbrx_write_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(async_fifo_mbrx_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_MBRX_AGENT", "async_fifo_mbrx_agt_cfg_obj not found in config_db for async_fifo_mbrx_write_agent")

    drv_mon_cfg = async_fifo_mbrx_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.async_fifo_mbrx_vif = cfg.async_fifo_mbrx_vif;

    uvm_config_db#(async_fifo_mbrx_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = async_fifo_mbrx_write_sequencer::type_id::create("seqr", this);
      drv  = async_fifo_mbrx_write_driver::type_id::create("drv", this);
    end

    mon = async_fifo_mbrx_write_monitor::type_id::create("mon", this);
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

`endif // ASYNC_FIFO_MBRX_WRITE_AGENT_SVH
