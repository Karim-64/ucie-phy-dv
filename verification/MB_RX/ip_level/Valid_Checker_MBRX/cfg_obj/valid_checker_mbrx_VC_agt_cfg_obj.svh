`ifndef VALID_CHECKER_MBRX_VC_AGT_CFG_OBJ_SVH
`define VALID_CHECKER_MBRX_VC_AGT_CFG_OBJ_SVH

class valid_checker_mbrx_VC_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(valid_checker_mbrx_VC_agt_cfg_obj)

  virtual valid_checker_mbrx_vc_if#(FRAME_LENGTH) valid_checker_mbrx_vif;
  uvm_active_passive_enum is_active;
  bit valid_checker_mbrx_VC_has_monitor;

  function new(string name = "valid_checker_mbrx_VC_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_VC_AGT_CFG_OBJ_SVH
