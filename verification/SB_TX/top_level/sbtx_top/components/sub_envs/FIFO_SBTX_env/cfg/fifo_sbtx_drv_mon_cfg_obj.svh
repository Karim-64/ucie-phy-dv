`ifndef FIFO_SBTX_DRV_MON_CFG_OBJ_SVH
`define FIFO_SBTX_DRV_MON_CFG_OBJ_SVH

class FIFO_SBTX_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(FIFO_SBTX_drv_mon_cfg_obj)

  virtual FIFO_SBTX_if #(FIFO_WIDTH, FIFO_DEPTH) FIFO_SBTX_vif;

  function new(string name = "FIFO_SBTX_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // FIFO_SBTX_DRV_MON_CFG_OBJ_SVH
