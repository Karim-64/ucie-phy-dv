`ifndef VALTRAIN_GENERATOR_DRV_MON_CFG_OBJ_SVH
`define VALTRAIN_GENERATOR_DRV_MON_CFG_OBJ_SVH

class VALTRAIN_Generator_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(VALTRAIN_Generator_drv_mon_cfg_obj)

  virtual VALTRAIN_Generator_if #() VALTRAIN_Generator_vif;

  function new(string name = "VALTRAIN_Generator_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // VALTRAIN_GENERATOR_DRV_MON_CFG_OBJ_SVH
