`ifndef SBTX_TOP_SBRX_COMP_DRV_MON_CFG_OBJ_SVH
`define SBTX_TOP_SBRX_COMP_DRV_MON_CFG_OBJ_SVH

class sbtx_top_sbrx_comp_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(sbtx_top_sbrx_comp_drv_mon_cfg_obj)

  virtual sbtx_top_sbrx_comp_if#(NC, FIFO_DEPTH, DATA_WIDTH) sbtx_top_vif;

  function new(string name = "sbtx_top_sbrx_comp_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // SBTX_TOP_SBRX_COMP_DRV_MON_CFG_OBJ_SVH
