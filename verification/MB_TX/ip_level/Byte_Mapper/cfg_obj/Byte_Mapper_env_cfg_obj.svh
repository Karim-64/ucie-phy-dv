`ifndef BYTE_MAPPER_ENV_CFG_OBJ_SVH
`define BYTE_MAPPER_ENV_CFG_OBJ_SVH

class Byte_Mapper_env_cfg_obj extends uvm_object;
  `uvm_object_utils(Byte_Mapper_env_cfg_obj);

  virtual Byte_Mapper_if#() Byte_Mapper_vif;
  uvm_active_passive_enum active_passive_agents [string];
  bit Byte_Mapper_has_scoreboard;
  bit Byte_Mapper_has_subscriber;
  bit Byte_Mapper_has_agent;
  bit Byte_Mapper_has_monitor;

  function new(string name = "Byte_Mapper_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // BYTE_MAPPER_ENV_CFG_OBJ_SVH
