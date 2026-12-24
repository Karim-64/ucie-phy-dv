`ifndef ALL_LANES_DESERIALIZERS_MBRX_ENV_CFG_OBJ_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_ENV_CFG_OBJ_SVH

class all_lanes_deserializers_mbrx_env_cfg_obj extends uvm_object;
  `uvm_object_utils(all_lanes_deserializers_mbrx_env_cfg_obj);

  virtual all_lanes_deserializers_mbrx_if#(FRAME_LENGTH, NUM_LANES, W_D_SIZE) all_lanes_deserializers_mbrx_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit all_lanes_deserializers_mbrx_has_scoreboard;
  bit all_lanes_deserializers_mbrx_has_subscriber;
  bit all_lanes_deserializers_mbrx_has_agent;
  bit all_lanes_deserializers_mbrx_has_monitor;

  function new(string name = "all_lanes_deserializers_mbrx_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_ENV_CFG_OBJ_SVH
