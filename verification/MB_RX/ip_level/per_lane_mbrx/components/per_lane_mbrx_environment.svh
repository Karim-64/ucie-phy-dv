`ifndef PER_LANE_MBRX_ENVIRONMENT_SVH
`define PER_LANE_MBRX_ENVIRONMENT_SVH

class per_lane_mbrx_environment extends uvm_env;
  `uvm_component_utils(per_lane_mbrx_environment)

  per_lane_mbrx_agent agt;
  per_lane_mbrx_scoreboard sb;
  per_lane_mbrx_subscriber sub;

  per_lane_mbrx_env_cfg_obj cfg;
  per_lane_mbrx_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(per_lane_mbrx_sequence_item) per_lane_mbrx_env_aport;

  function new(string name = "per_lane_mbrx_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    per_lane_mbrx_env_aport = new("per_lane_mbrx_env_aport", this);

    if (!uvm_config_db#(per_lane_mbrx_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PER_LANE_MBRX_ENV", "per_lane_mbrx_env_cfg_obj not found in config_db for per_lane_mbrx_environment")

    if (cfg.per_lane_mbrx_has_agent) begin
      agt_cfg = per_lane_mbrx_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.per_lane_mbrx_vif = cfg.per_lane_mbrx_vif;
      agt_cfg.is_active = cfg.active_passive_agents["per_lane_mbrx"];

      uvm_config_db#(per_lane_mbrx_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.per_lane_mbrx_has_agent)
      agt = per_lane_mbrx_agent::type_id::create("agt", this);

    if (cfg.per_lane_mbrx_has_scoreboard)
      sb = per_lane_mbrx_scoreboard::type_id::create("sb", this);

    if (cfg.per_lane_mbrx_has_subscriber)
      sub = per_lane_mbrx_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.per_lane_mbrx_has_agent) begin
      if (cfg.per_lane_mbrx_has_scoreboard)
        agt.agt_aport.connect(sb.sb_aexport);

      if (cfg.per_lane_mbrx_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(per_lane_mbrx_env_aport);
    end
  endfunction
endclass

`endif // PER_LANE_MBRX_ENVIRONMENT_SVH
