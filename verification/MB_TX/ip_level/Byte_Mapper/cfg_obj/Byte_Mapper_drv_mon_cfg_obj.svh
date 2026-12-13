`ifndef BYTE_MAPPER_DRV_MON_CFG_OBJ_SVH
`define BYTE_MAPPER_DRV_MON_CFG_OBJ_SVH

class Byte_Mapper_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(Byte_Mapper_drv_mon_cfg_obj)

  virtual Byte_Mapper_if #() Byte_Mapper_vif;

  function new(string name = "Byte_Mapper_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // BYTE_MAPPER_DRV_MON_CFG_OBJ_SVH
