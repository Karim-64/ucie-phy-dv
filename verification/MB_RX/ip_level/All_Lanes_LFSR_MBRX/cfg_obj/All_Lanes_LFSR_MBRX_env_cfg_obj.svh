`ifndef ALL_LANES_LFSR_MBRX_ENV_CFG_OBJ_SVH
`define ALL_LANES_LFSR_MBRX_ENV_CFG_OBJ_SVH

class All_Lanes_LFSR_MBRX_env_cfg_obj extends uvm_object;
  `uvm_object_utils(All_Lanes_LFSR_MBRX_env_cfg_obj);

  virtual All_Lanes_LFSR_MBRX_if#(LFSR_WIDTH, NUM_LANES) All_Lanes_LFSR_MBRX_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit All_Lanes_LFSR_MBRX_has_scoreboard;
  bit All_Lanes_LFSR_MBRX_has_subscriber;
  bit All_Lanes_LFSR_MBRX_has_agent;
  bit All_Lanes_LFSR_MBRX_has_monitor;

  function new(string name = "All_Lanes_LFSR_MBRX_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // ALL_LANES_LFSR_MBRX_ENV_CFG_OBJ_SVH
