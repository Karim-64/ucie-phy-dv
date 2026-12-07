`ifndef ASYNC_FIFO_SBRX_write_MONITOR_SVH
`define ASYNC_FIFO_SBRX_write_MONITOR_SVH

class async_fifo_sbrx_write_monitor extends uvm_monitor;
  `uvm_component_utils(async_fifo_sbrx_write_monitor)

  async_fifo_sbrx_sequence_item seq_item;
  async_fifo_sbrx_sequence_item seqr_item;
  async_fifo_sbrx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(async_fifo_sbrx_sequence_item, async_fifo_sbrx_write_monitor) mon_aimp;
  uvm_analysis_port#(async_fifo_sbrx_sequence_item) mon_aport;

  function new(string name = "async_fifo_sbrx_write_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(async_fifo_sbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_SBRX_MON", "async_fifo_sbrx_cfg_obj not found in config_db for async_fifo_sbrx_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(async_fifo_sbrx_sequence_item t);
    // Kept for agent TLM compatibility; monitor samples DUT pins directly via wr_mon_cb
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(cfg.async_fifo_sbrx_vif.wr_mon_cb);
      seq_item = async_fifo_sbrx_sequence_item::type_id::create("seq_item");
      seq_item.sb_sys_rst         = cfg.async_fifo_sbrx_vif.wr_mon_cb.sb_sys_rst;
      seq_item.async_fifo_wr_en   = cfg.async_fifo_sbrx_vif.wr_mon_cb.async_fifo_wr_en;
      seq_item.async_fifo_data_in = cfg.async_fifo_sbrx_vif.wr_mon_cb.async_fifo_data_in;
      seq_item.i_Data_Marker      = cfg.async_fifo_sbrx_vif.wr_mon_cb.i_Data_Marker;
      seq_item.i_D2D_PHY_Marker   = cfg.async_fifo_sbrx_vif.wr_mon_cb.i_D2D_PHY_Marker;
      seq_item.i_Comp_Marker      = cfg.async_fifo_sbrx_vif.wr_mon_cb.i_Comp_Marker;
      seq_item.async_fifo_full    = cfg.async_fifo_sbrx_vif.wr_mon_cb.async_fifo_full;
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ASYNC_FIFO_SBRX_MONITOR_SVH
