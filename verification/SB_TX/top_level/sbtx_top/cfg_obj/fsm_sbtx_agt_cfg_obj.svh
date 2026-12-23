`ifndef FSM_SBTX_AGT_CFG_OBJ_SVH
`define FSM_SBTX_AGT_CFG_OBJ_SVH

class fsm_sbtx_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(fsm_sbtx_agt_cfg_obj);

  virtual fsm_sbtx_if#() fsm_sbtx_vif;
  virtual fifo_bfm_if    fifo_bfm_vif;
  uvm_active_passive_enum is_active;
  bit fsm_sbtx_has_monitor;

  function new(string name = "fsm_sbtx_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // FSM_SBTX_AGT_CFG_OBJ_SVH
