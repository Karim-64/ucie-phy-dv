`ifndef TX_CONTROLLER_ENV_CFG_OBJ_SVH
`define TX_CONTROLLER_ENV_CFG_OBJ_SVH

class TX_Controller_env_cfg_obj extends uvm_object;
  `uvm_object_utils(TX_Controller_env_cfg_obj);

  virtual TX_Controller_if#() TX_Controller_vif;
  virtual VALTRAIN_Generator_bfm_if VALTRAIN_Generator_bfm_vif;
  virtual Byte_Mapper_bfm_if Byte_Mapper_bfm_vif;
  virtual PerLaneID_Generator_bfm_if PerLaneID_Generator_bfm_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit TX_Controller_has_scoreboard;
  bit TX_Controller_has_subscriber;
  bit TX_Controller_has_agent;
  bit TX_Controller_has_monitor;

  function new(string name = "TX_Controller_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TX_CONTROLLER_ENV_CFG_OBJ_SVH
