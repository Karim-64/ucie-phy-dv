`ifndef ASYNC_FIFO_SBRX_WRITE_DRIVER_SVH
`define ASYNC_FIFO_SBRX_WRITE_DRIVER_SVH

// async_fifo_sbrx_driver.svh
// Driver for the async_fifo_sbrx sub-environment.
// Drives stimulus on the async_fifo_sbrx virtual interface using async_fifo_sbrx_sequence_item.

class async_fifo_sbrx_write_driver extends uvm_driver #(async_fifo_sbrx_sequence_item);
  `uvm_component_utils(async_fifo_sbrx_write_driver)

  async_fifo_sbrx_sequence_item seq_item;
  async_fifo_sbrx_drv_mon_cfg_obj cfg;

  function new(string name = "async_fifo_sbrx_write_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(async_fifo_sbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_SBRX_DRV", "async_fifo_sbrx_drv_mon_cfg_obj not found in config_db for async_fifo_sbrx_write_driver")
    seq_item = async_fifo_sbrx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.async_fifo_sbrx_vif.wr_drv_cb);

      cfg.async_fifo_sbrx_vif.wr_drv_cb.sb_sys_rst         <= seq_item.sb_sys_rst;
      cfg.async_fifo_sbrx_vif.wr_drv_cb.async_fifo_wr_en   <= seq_item.async_fifo_wr_en;
      cfg.async_fifo_sbrx_vif.wr_drv_cb.async_fifo_data_in <= seq_item.async_fifo_data_in;
      cfg.async_fifo_sbrx_vif.wr_drv_cb.i_Data_Marker      <= seq_item.i_Data_Marker;
      cfg.async_fifo_sbrx_vif.wr_drv_cb.i_D2D_PHY_Marker   <= seq_item.i_D2D_PHY_Marker;
      cfg.async_fifo_sbrx_vif.wr_drv_cb.i_Comp_Marker      <= seq_item.i_Comp_Marker;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // ASYNC_FIFO_SBRX_DRIVER_SVH
