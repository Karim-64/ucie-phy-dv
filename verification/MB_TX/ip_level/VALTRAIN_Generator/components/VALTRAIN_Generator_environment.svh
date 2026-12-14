`ifndef VALTRAIN_GENERATOR_ENVIRONMENT_SVH
`define VALTRAIN_GENERATOR_ENVIRONMENT_SVH

class VALTRAIN_Generator_environment extends uvm_env;
  `uvm_component_utils(VALTRAIN_Generator_environment)

  VALTRAIN_Generator_agent agt;
  VALTRAIN_Generator_scoreboard sb;
  VALTRAIN_Generator_subscriber sub;

  VALTRAIN_Generator_env_cfg_obj cfg;
  VALTRAIN_Generator_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(VALTRAIN_Generator_sequence_item) VALTRAIN_Generator_env_aport;

  function new(string name = "VALTRAIN_Generator_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    VALTRAIN_Generator_env_aport = new("VALTRAIN_Generator_env_aport", this);

    if (!uvm_config_db#(VALTRAIN_Generator_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALTRAIN_GENERATOR_ENV", "VALTRAIN_Generator_env_cfg_obj not found in config_db for VALTRAIN_Generator_environment")

    if (cfg.VALTRAIN_Generator_has_agent) begin
      agt_cfg = VALTRAIN_Generator_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.VALTRAIN_Generator_vif = cfg.VALTRAIN_Generator_vif;
      agt_cfg.is_active = cfg.active_passive_agents["VALTRAIN_Generator"];

      uvm_config_db#(VALTRAIN_Generator_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.VALTRAIN_Generator_has_agent)
      agt = VALTRAIN_Generator_agent::type_id::create("agt", this);

    if (cfg.VALTRAIN_Generator_has_scoreboard)
      sb = VALTRAIN_Generator_scoreboard::type_id::create("sb", this);

    if (cfg.VALTRAIN_Generator_has_subscriber)
      sub = VALTRAIN_Generator_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.VALTRAIN_Generator_has_agent) begin
      if (cfg.VALTRAIN_Generator_has_scoreboard)
        agt.agt_aport.connect(sb.valid_train_generator_analysis_export);

      if (cfg.VALTRAIN_Generator_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(VALTRAIN_Generator_env_aport);
    end
  endfunction
endclass

`endif // VALTRAIN_GENERATOR_ENVIRONMENT_SVH
