`ifndef ASYNC_FIFO_MBRX_WRITE_DRIVER_SVH
`define ASYNC_FIFO_MBRX_WRITE_DRIVER_SVH

//=============================================================================
// Write-domain driver (i_w_clk). Drives i_w_rstn, i_w_inc and i_w_data.
//=============================================================================
class async_fifo_mbrx_write_driver extends uvm_driver #(async_fifo_mbrx_sequence_item);
  `uvm_component_utils(async_fifo_mbrx_write_driver)

  async_fifo_mbrx_sequence_item seq_item;
  async_fifo_mbrx_drv_mon_cfg_obj cfg;

  function new(string name = "async_fifo_mbrx_write_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(async_fifo_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_MBRX_DRV", "async_fifo_mbrx_drv_mon_cfg_obj not found in config_db for async_fifo_mbrx_write_driver")
    seq_item = async_fifo_mbrx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.async_fifo_mbrx_vif.wr_drv_cb);

      cfg.async_fifo_mbrx_vif.wr_drv_cb.i_w_rstn <= seq_item.i_w_rstn;
      cfg.async_fifo_mbrx_vif.wr_drv_cb.i_w_inc  <= seq_item.i_w_inc;
      cfg.async_fifo_mbrx_vif.wr_drv_cb.i_w_data <= seq_item.i_w_data;

      seq_item_port.item_done();
    end
  endtask
endclass

`endif // ASYNC_FIFO_MBRX_WRITE_DRIVER_SVH
