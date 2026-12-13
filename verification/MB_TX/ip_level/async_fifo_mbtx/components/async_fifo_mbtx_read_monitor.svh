`ifndef ASYNC_FIFO_MBTX_READ_MONITOR_SVH
`define ASYNC_FIFO_MBTX_READ_MONITOR_SVH

//=============================================================================
// Read-domain monitor (MB_CLK).
// Samples RD_EN, EMPTY and the registered read data every MB_CLK posedge.
//=============================================================================
class async_fifo_mbtx_read_monitor extends uvm_monitor;
  `uvm_component_utils(async_fifo_mbtx_read_monitor)

  async_fifo_mbtx_sequence_item seq_item;
  async_fifo_mbtx_sequence_item seqr_item;
  async_fifo_mbtx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(async_fifo_mbtx_sequence_item, async_fifo_mbtx_read_monitor) mon_aimp;
  uvm_analysis_port#(async_fifo_mbtx_sequence_item) mon_aport;

  function new(string name = "async_fifo_mbtx_read_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(async_fifo_mbtx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_MBTX_MON", "async_fifo_mbtx_drv_mon_cfg_obj not found in config_db for async_fifo_mbtx_read_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(async_fifo_mbtx_sequence_item t);
    seqr_item = async_fifo_mbtx_sequence_item::type_id::create("seqr_item");
    seqr_item.rst_n = t.rst_n;
    seqr_item.RD_EN = t.RD_EN;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = async_fifo_mbtx_sequence_item::type_id::create("seq_item");
      @(cfg.async_fifo_mbtx_vif.rd_mon_cb);
      if (seqr_item) begin
        seq_item.rst_n <= seqr_item.rst_n;
        seq_item.RD_EN <= seqr_item.RD_EN;
      end
      seq_item.lp_data_Synch <= cfg.async_fifo_mbtx_vif.rd_mon_cb.lp_data_Synch;
      seq_item.EMPTY <= cfg.async_fifo_mbtx_vif.rd_mon_cb.EMPTY;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ASYNC_FIFO_MBTX_READ_MONITOR_SVH
