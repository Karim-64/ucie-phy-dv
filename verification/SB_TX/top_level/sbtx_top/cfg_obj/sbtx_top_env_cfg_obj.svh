`ifndef SBTX_TOP_ENV_CFG_OBJ_SVH
`define SBTX_TOP_ENV_CFG_OBJ_SVH

class sbtx_top_env_cfg_obj extends uvm_object;
  `uvm_object_utils(sbtx_top_env_cfg_obj)

  // Virtual interfaces (one per agent)
  virtual sbtx_top_ctrl_mod_if#(NC, FIFO_DEPTH, DATA_WIDTH) ctrl_mod_vif;
  virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH) sbrx_sbinit_vif;
  virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH) sb_serial_vif;

  uvm_active_passive_enum active_passive_agents [string];
  bit sbtx_top_has_scoreboard;
  bit sbtx_top_has_coverage;
  bit sbtx_top_has_ctrl_mod_agent;
  bit sbtx_top_has_sbrx_sbinit_agent;
  bit sbtx_top_has_sb_serial_agent;

  function new(string name = "sbtx_top_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // SBTX_TOP_ENV_CFG_OBJ_SVH
