`ifndef PRIORITYREGISTERBLOCK_SBRX_AGT_CFG_OBJ_SVH
`define PRIORITYREGISTERBLOCK_SBRX_AGT_CFG_OBJ_SVH

class PriorityRegisterBlock_SBRX_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(PriorityRegisterBlock_SBRX_agt_cfg_obj);

  virtual PriorityRegisterBlock_SBRX_if#(DATA_WIDTH, CHUNK_WIDTH) PriorityRegisterBlock_SBRX_vif;
  uvm_active_passive_enum is_active;
  bit PriorityRegisterBlock_SBRX_has_monitor;

  function new(string name = "PriorityRegisterBlock_SBRX_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_AGT_CFG_OBJ_SVH
