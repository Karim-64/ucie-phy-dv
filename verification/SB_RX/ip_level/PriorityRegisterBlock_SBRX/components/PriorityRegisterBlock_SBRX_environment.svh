`ifndef PRIORITYREGISTERBLOCK_SBRX_ENVIRONMENT_SVH
`define PRIORITYREGISTERBLOCK_SBRX_ENVIRONMENT_SVH

class PriorityRegisterBlock_SBRX_environment extends uvm_env;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_environment)

  PriorityRegisterBlock_SBRX_agent agt;
  PriorityRegisterBlock_SBRX_scoreboard sb;
  PriorityRegisterBlock_SBRX_subscriber sub;

  PriorityRegisterBlock_SBRX_env_cfg_obj cfg;
  PriorityRegisterBlock_SBRX_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(PriorityRegisterBlock_SBRX_sequence_item) PriorityRegisterBlock_SBRX_env_aport;

  function new(string name = "PriorityRegisterBlock_SBRX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    PriorityRegisterBlock_SBRX_env_aport = new("PriorityRegisterBlock_SBRX_env_aport", this);

    if (!uvm_config_db#(PriorityRegisterBlock_SBRX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PRIORITYREGISTERBLOCK_SBRX_ENV", "PriorityRegisterBlock_SBRX_env_cfg_obj not found in config_db for PriorityRegisterBlock_SBRX_environment")

    if (cfg.PriorityRegisterBlock_SBRX_has_agent) begin
      agt_cfg = PriorityRegisterBlock_SBRX_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.PriorityRegisterBlock_SBRX_vif = cfg.PriorityRegisterBlock_SBRX_vif;
      agt_cfg.is_active = cfg.active_passive_agents["PriorityRegisterBlock_SBRX"];

      uvm_config_db#(PriorityRegisterBlock_SBRX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.PriorityRegisterBlock_SBRX_has_agent)
      agt = PriorityRegisterBlock_SBRX_agent::type_id::create("agt", this);

    if (cfg.PriorityRegisterBlock_SBRX_has_scoreboard)
      sb = PriorityRegisterBlock_SBRX_scoreboard::type_id::create("sb", this);

    if (cfg.PriorityRegisterBlock_SBRX_has_subscriber)
      sub = PriorityRegisterBlock_SBRX_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.PriorityRegisterBlock_SBRX_has_agent) begin
      if (cfg.PriorityRegisterBlock_SBRX_has_scoreboard)
        agt.agt_aport.connect(sb.exp);

      if (cfg.PriorityRegisterBlock_SBRX_has_subscriber)
        agt.agt_aport.connect(sub.exp);

      agt.agt_aport.connect(PriorityRegisterBlock_SBRX_env_aport);
    end
  endfunction
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_ENVIRONMENT_SVH
