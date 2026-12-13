`ifndef TOGGLE_SYNCHRONIZER_SLOW_DRV_MON_CFG_OBJ_SVH
`define TOGGLE_SYNCHRONIZER_SLOW_DRV_MON_CFG_OBJ_SVH

class toggle_synchronizer_slow_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(toggle_synchronizer_slow_drv_mon_cfg_obj)

  virtual toggle_synchronizer_slow_if #() toggle_synchronizer_slow_vif;

  function new(string name = "toggle_synchronizer_slow_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_SLOW_DRV_MON_CFG_OBJ_SVH
