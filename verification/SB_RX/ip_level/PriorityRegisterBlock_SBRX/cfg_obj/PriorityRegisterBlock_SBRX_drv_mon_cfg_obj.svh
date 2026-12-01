`ifndef PRIORITYREGISTERBLOCK_SBRX_DRV_MON_CFG_OBJ_SVH
`define PRIORITYREGISTERBLOCK_SBRX_DRV_MON_CFG_OBJ_SVH

class PriorityRegisterBlock_SBRX_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_drv_mon_cfg_obj)

  virtual PriorityRegisterBlock_SBRX_if #(DATA_WIDTH, CHUNK_WIDTH) PriorityRegisterBlock_SBRX_vif;

  function new(string name = "PriorityRegisterBlock_SBRX_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_DRV_MON_CFG_OBJ_SVH
