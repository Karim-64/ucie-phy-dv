`ifndef PERLANEID_GENERATOR_ENVIRONMENT_SVH
`define PERLANEID_GENERATOR_ENVIRONMENT_SVH

class PerLaneID_Generator_environment extends uvm_env;
  `uvm_component_utils(PerLaneID_Generator_environment)

  PerLaneID_Generator_agent agt;
  PerLaneID_Generator_scoreboard sb;
  PerLaneID_Generator_subscriber sub;

  PerLaneID_Generator_env_cfg_obj cfg;
  PerLaneID_Generator_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(PerLaneID_Generator_sequence_item) PerLaneID_Generator_env_aport;

  function new(string name = "PerLaneID_Generator_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    PerLaneID_Generator_env_aport = new("PerLaneID_Generator_env_aport", this);

    if (!uvm_config_db#(PerLaneID_Generator_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PERLANEID_GENERATOR_ENV", "PerLaneID_Generator_env_cfg_obj not found in config_db for PerLaneID_Generator_environment")

    if (cfg.PerLaneID_Generator_has_agent) begin
      agt_cfg = PerLaneID_Generator_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.PerLaneID_Generator_vif = cfg.PerLaneID_Generator_vif;
      agt_cfg.is_active = cfg.active_passive_agents["PerLaneID_Generator"];

      uvm_config_db#(PerLaneID_Generator_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.PerLaneID_Generator_has_agent)
      agt = PerLaneID_Generator_agent::type_id::create("agt", this);

    if (cfg.PerLaneID_Generator_has_scoreboard)
      sb = PerLaneID_Generator_scoreboard::type_id::create("sb", this);

    if (cfg.PerLaneID_Generator_has_subscriber)
      sub = PerLaneID_Generator_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.PerLaneID_Generator_has_agent) begin
      if (cfg.PerLaneID_Generator_has_scoreboard)
        agt.agt_aport.connect(sb.PerLaneID_Generator_analysis_export);

      if (cfg.PerLaneID_Generator_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(PerLaneID_Generator_env_aport);
    end
  endfunction
endclass

`endif // PERLANEID_GENERATOR_ENVIRONMENT_SVH
