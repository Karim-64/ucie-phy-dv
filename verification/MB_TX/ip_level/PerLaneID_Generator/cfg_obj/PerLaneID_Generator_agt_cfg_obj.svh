`ifndef PERLANEID_GENERATOR_AGT_CFG_OBJ_SVH
`define PERLANEID_GENERATOR_AGT_CFG_OBJ_SVH

class PerLaneID_Generator_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(PerLaneID_Generator_agt_cfg_obj);

  virtual PerLaneID_Generator_if#() PerLaneID_Generator_vif;
  uvm_active_passive_enum is_active;
  bit PerLaneID_Generator_has_monitor;

  function new(string name = "PerLaneID_Generator_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PERLANEID_GENERATOR_AGT_CFG_OBJ_SVH
