`ifndef ASYNC_FIFO_SBRX_DRV_MON_CFG_OBJ_SVH
`define ASYNC_FIFO_SBRX_DRV_MON_CFG_OBJ_SVH

class async_fifo_sbrx_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(async_fifo_sbrx_drv_mon_cfg_obj)

  virtual async_fifo_sbrx_if #(DATA_WIDTH) async_fifo_sbrx_vif;

  function new(string name = "async_fifo_sbrx_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // ASYNC_FIFO_SBRX_DRV_MON_CFG_OBJ_SVH
