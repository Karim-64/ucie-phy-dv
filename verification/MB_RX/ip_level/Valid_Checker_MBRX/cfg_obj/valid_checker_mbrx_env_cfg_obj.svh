`ifndef VALID_CHECKER_MBRX_ENV_CFG_OBJ_SVH
`define VALID_CHECKER_MBRX_ENV_CFG_OBJ_SVH

class valid_checker_mbrx_env_cfg_obj extends uvm_object;
  `uvm_object_utils(valid_checker_mbrx_env_cfg_obj)

  // Virtual interfaces (one per agent)
  virtual valid_checker_mbrx_vc_if#(FRAME_LENGTH) vc_vif;

  uvm_active_passive_enum active_passive_agents [string];
  bit valid_checker_mbrx_has_scoreboard;
  bit valid_checker_mbrx_has_coverage;
  bit valid_checker_mbrx_has_VC_agent;

  function new(string name = "valid_checker_mbrx_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_ENV_CFG_OBJ_SVH
