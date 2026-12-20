`ifndef ASYNC_FIFO_MBTX_WRITE_MONITOR_SVH
`define ASYNC_FIFO_MBTX_WRITE_MONITOR_SVH

//=============================================================================
// Write-domain monitor (lclk).
// Samples the write-side inputs and the FULL flag every lclk posedge.
//=============================================================================
class async_fifo_mbtx_write_monitor extends uvm_monitor;
  `uvm_component_utils(async_fifo_mbtx_write_monitor)

  async_fifo_mbtx_sequence_item seq_item;
  async_fifo_mbtx_sequence_item seqr_item;
  async_fifo_mbtx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(async_fifo_mbtx_sequence_item, async_fifo_mbtx_write_monitor) mon_aimp;
  uvm_analysis_port#(async_fifo_mbtx_sequence_item) mon_aport;

  function new(string name = "async_fifo_mbtx_write_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(async_fifo_mbtx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_MBTX_MON", "async_fifo_mbtx_drv_mon_cfg_obj not found in config_db for async_fifo_mbtx_write_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(async_fifo_mbtx_sequence_item t);
    seqr_item = async_fifo_mbtx_sequence_item::type_id::create("seqr_item");
    seqr_item.lclk_RST = t.lclk_RST;
    seqr_item.lp_valid = t.lp_valid;
    seqr_item.lp_irdy  = t.lp_irdy;
    seqr_item.wr_en    = t.wr_en;
    seqr_item.lp_data  = t.lp_data;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = async_fifo_mbtx_sequence_item::type_id::create("seq_item");
      @(cfg.async_fifo_mbtx_vif.wr_mon_cb);
      if (seqr_item) begin
        seq_item.lclk_RST <= seqr_item.lclk_RST;
        seq_item.lp_valid <= seqr_item.lp_valid;
        seq_item.lp_irdy  <= seqr_item.lp_irdy;
        seq_item.wr_en    <= seqr_item.wr_en;
        seq_item.lp_data  <= seqr_item.lp_data;
      end
      seq_item.FULL <= cfg.async_fifo_mbtx_vif.wr_mon_cb.FULL;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ASYNC_FIFO_MBTX_WRITE_MONITOR_SVH
