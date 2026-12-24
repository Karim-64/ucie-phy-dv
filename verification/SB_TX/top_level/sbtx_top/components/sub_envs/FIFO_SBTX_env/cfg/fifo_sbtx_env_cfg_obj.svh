`ifndef FIFO_SBTX_ENV_CFG_OBJ_SVH
`define FIFO_SBTX_ENV_CFG_OBJ_SVH

class FIFO_SBTX_env_cfg_obj extends uvm_object;
  `uvm_object_utils(FIFO_SBTX_env_cfg_obj);

  virtual FIFO_SBTX_if#(FIFO_WIDTH, FIFO_DEPTH) FIFO_SBTX_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit FIFO_SBTX_has_scoreboard;
  bit FIFO_SBTX_has_subscriber;
  bit FIFO_SBTX_has_agent;
  bit FIFO_SBTX_has_monitor;

  function new(string name = "FIFO_SBTX_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // FIFO_SBTX_ENV_CFG_OBJ_SVH
