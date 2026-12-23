`ifndef ASYNC_FIFO_MBRX_READ_MONITOR_SVH
`define ASYNC_FIFO_MBRX_READ_MONITOR_SVH

//=============================================================================
// Read-domain monitor (i_r_clk).
// Samples i_r_rstn, i_r_inc, o_empty and the combinational head chunk
// o_r_data every i_r_clk posedge. The clocking block samples before the edge,
// which is exactly the data a legal consumer takes with i_r_inc.
//=============================================================================
class async_fifo_mbrx_read_monitor extends uvm_monitor;
  `uvm_component_utils(async_fifo_mbrx_read_monitor)

  async_fifo_mbrx_sequence_item seq_item;
  async_fifo_mbrx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(async_fifo_mbrx_sequence_item, async_fifo_mbrx_read_monitor) mon_aimp;
  uvm_analysis_port#(async_fifo_mbrx_sequence_item) mon_aport;

  function new(string name = "async_fifo_mbrx_read_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(async_fifo_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_MBRX_MON", "async_fifo_mbrx_drv_mon_cfg_obj not found in config_db for async_fifo_mbrx_read_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp  = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Sequencer-side copy (kept so the agent wiring is unchanged).
  function void write(async_fifo_mbrx_sequence_item t);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = async_fifo_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.async_fifo_mbrx_vif.rd_mon_cb);
      seq_item.i_r_rstn = cfg.async_fifo_mbrx_vif.rd_mon_cb.i_r_rstn;
      seq_item.i_r_inc  = cfg.async_fifo_mbrx_vif.rd_mon_cb.i_r_inc;
      seq_item.o_r_data = cfg.async_fifo_mbrx_vif.rd_mon_cb.o_r_data;
      seq_item.o_empty  = cfg.async_fifo_mbrx_vif.rd_mon_cb.o_empty;
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ASYNC_FIFO_MBRX_READ_MONITOR_SVH
