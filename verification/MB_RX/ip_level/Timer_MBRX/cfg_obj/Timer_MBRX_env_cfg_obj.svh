`ifndef TIMER_MBRX_ENV_CFG_OBJ_SVH
`define TIMER_MBRX_ENV_CFG_OBJ_SVH

class Timer_MBRX_env_cfg_obj extends uvm_object;
  `uvm_object_utils(Timer_MBRX_env_cfg_obj);

  virtual Timer_MBRX_if#(NO_OF_CYCLES) Timer_MBRX_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit Timer_MBRX_has_scoreboard;
  bit Timer_MBRX_has_subscriber;
  bit Timer_MBRX_has_agent;
  bit Timer_MBRX_has_monitor;

  function new(string name = "Timer_MBRX_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TIMER_MBRX_ENV_CFG_OBJ_SVH
