`ifndef TOGGLE_SYNCHRONIZER_ENV_CFG_OBJ_SVH
`define TOGGLE_SYNCHRONIZER_ENV_CFG_OBJ_SVH

class toggle_synchronizer_env_cfg_obj extends uvm_object;
  `uvm_object_utils(toggle_synchronizer_env_cfg_obj);

  bit toggle_synchronizer_has_scoreboard;
  bit toggle_synchronizer_has_subscriber;

  virtual toggle_synchronizer_slow_if#() toggle_synchronizer_slow_vif;
  uvm_active_passive_enum slow_active_passive_agents;
  bit toggle_synchronizer_slow_has_agent;

  virtual toggle_synchronizer_fast_if#() toggle_synchronizer_fast_vif;
  uvm_active_passive_enum fast_active_passive_agents;
  bit toggle_synchronizer_fast_has_agent;

  function new(string name = "toggle_synchronizer_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_ENV_CFG_OBJ_SVH
