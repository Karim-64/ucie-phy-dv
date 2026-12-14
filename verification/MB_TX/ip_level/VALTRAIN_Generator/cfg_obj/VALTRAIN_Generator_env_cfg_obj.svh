`ifndef VALTRAIN_GENERATOR_ENV_CFG_OBJ_SVH
`define VALTRAIN_GENERATOR_ENV_CFG_OBJ_SVH

class VALTRAIN_Generator_env_cfg_obj extends uvm_object;
  `uvm_object_utils(VALTRAIN_Generator_env_cfg_obj);

  virtual VALTRAIN_Generator_if#() VALTRAIN_Generator_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit VALTRAIN_Generator_has_scoreboard;
  bit VALTRAIN_Generator_has_subscriber;
  bit VALTRAIN_Generator_has_agent;
  bit VALTRAIN_Generator_has_monitor;

  function new(string name = "VALTRAIN_Generator_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // VALTRAIN_GENERATOR_ENV_CFG_OBJ_SVH
