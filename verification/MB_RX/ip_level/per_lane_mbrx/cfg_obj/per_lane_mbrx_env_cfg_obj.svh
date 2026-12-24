`ifndef PER_LANE_MBRX_ENV_CFG_OBJ_SVH
`define PER_LANE_MBRX_ENV_CFG_OBJ_SVH

class per_lane_mbrx_env_cfg_obj extends uvm_object;
  `uvm_object_utils(per_lane_mbrx_env_cfg_obj);

  virtual per_lane_mbrx_if#(NUM_LANES) per_lane_mbrx_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit per_lane_mbrx_has_scoreboard;
  bit per_lane_mbrx_has_subscriber;
  bit per_lane_mbrx_has_agent;
  bit per_lane_mbrx_has_monitor;

  function new(string name = "per_lane_mbrx_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PER_LANE_MBRX_ENV_CFG_OBJ_SVH
