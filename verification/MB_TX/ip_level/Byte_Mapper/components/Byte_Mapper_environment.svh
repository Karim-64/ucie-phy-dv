`ifndef BYTE_MAPPER_ENVIRONMENT_SVH
`define BYTE_MAPPER_ENVIRONMENT_SVH

class Byte_Mapper_environment extends uvm_env;
  `uvm_component_utils(Byte_Mapper_environment)

  Byte_Mapper_agent agt;
  Byte_Mapper_scoreboard sb;
  Byte_Mapper_subscriber sub;

  Byte_Mapper_env_cfg_obj cfg;
  Byte_Mapper_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(Byte_Mapper_sequence_item) Byte_Mapper_env_aport;

  function new(string name = "Byte_Mapper_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    Byte_Mapper_env_aport = new("Byte_Mapper_env_aport", this);

    if (!uvm_config_db#(Byte_Mapper_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("BYTE_MAPPER_ENV", "Byte_Mapper_env_cfg_obj not found in config_db for Byte_Mapper_environment")

    if (cfg.Byte_Mapper_has_agent) begin
      agt_cfg = Byte_Mapper_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.Byte_Mapper_vif = cfg.Byte_Mapper_vif;
      agt_cfg.is_active = cfg.active_passive_agents["Byte_Mapper"];

      uvm_config_db#(Byte_Mapper_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.Byte_Mapper_has_agent)
      agt = Byte_Mapper_agent::type_id::create("agt", this);

    if (cfg.Byte_Mapper_has_scoreboard)
      sb = Byte_Mapper_scoreboard::type_id::create("sb", this);

    if (cfg.Byte_Mapper_has_subscriber)
      sub = Byte_Mapper_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.Byte_Mapper_has_agent) begin
      if (cfg.Byte_Mapper_has_scoreboard)
        agt.agt_aport.connect(sb.sb_aexp);

      if (cfg.Byte_Mapper_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(Byte_Mapper_env_aport);
    end
  endfunction
endclass

`endif // BYTE_MAPPER_ENVIRONMENT_SVH
