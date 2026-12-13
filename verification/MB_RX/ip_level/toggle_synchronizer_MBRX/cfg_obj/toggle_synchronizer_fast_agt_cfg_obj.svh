`ifndef TOGGLE_SYNCHRONIZER_FAST_AGT_CFG_OBJ_SVH
`define TOGGLE_SYNCHRONIZER_FAST_AGT_CFG_OBJ_SVH

class toggle_synchronizer_fast_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(toggle_synchronizer_fast_agt_cfg_obj);

  virtual toggle_synchronizer_fast_if#() toggle_synchronizer_fast_vif;
  uvm_active_passive_enum is_active;

  function new(string name = "toggle_synchronizer_fast_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_FAST_AGT_CFG_OBJ_SVH
