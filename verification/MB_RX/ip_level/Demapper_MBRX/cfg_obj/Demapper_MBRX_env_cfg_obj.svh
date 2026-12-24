`ifndef DEMAPPER_MBRX_ENV_CFG_OBJ_SVH
`define DEMAPPER_MBRX_ENV_CFG_OBJ_SVH

class Demapper_MBRX_env_cfg_obj extends uvm_object;
  `uvm_object_utils(Demapper_MBRX_env_cfg_obj)

  // Virtual interfaces (one per agent)
  virtual Demapper_MBRX_mb_in_if#(W_D_SIZE, R_D_SIZE_Bytes) mb_vif;
  virtual Demapper_MBRX_lclk_out_if#(W_D_SIZE, R_D_SIZE_Bytes) lclk_vif;

  uvm_active_passive_enum active_passive_agents [string];
  bit Demapper_MBRX_has_scoreboard;
  bit Demapper_MBRX_has_coverage;
  bit Demapper_MBRX_has_MB_agent;
  bit Demapper_MBRX_has_LCLK_agent;

  function new(string name = "Demapper_MBRX_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DEMAPPER_MBRX_ENV_CFG_OBJ_SVH
