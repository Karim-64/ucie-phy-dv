`ifndef PERLANEID_GENERATOR_DRV_MON_CFG_OBJ_SVH
`define PERLANEID_GENERATOR_DRV_MON_CFG_OBJ_SVH

class PerLaneID_Generator_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(PerLaneID_Generator_drv_mon_cfg_obj)

  virtual PerLaneID_Generator_if #() PerLaneID_Generator_vif;

  function new(string name = "PerLaneID_Generator_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PERLANEID_GENERATOR_DRV_MON_CFG_OBJ_SVH
