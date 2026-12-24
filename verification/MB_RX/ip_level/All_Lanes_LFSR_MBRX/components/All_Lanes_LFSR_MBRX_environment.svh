`ifndef ALL_LANES_LFSR_MBRX_ENVIRONMENT_SVH
`define ALL_LANES_LFSR_MBRX_ENVIRONMENT_SVH

class All_Lanes_LFSR_MBRX_environment extends uvm_env;
  `uvm_component_utils(All_Lanes_LFSR_MBRX_environment)

  All_Lanes_LFSR_MBRX_agent agt;
  All_Lanes_LFSR_MBRX_scoreboard sb;
  All_Lanes_LFSR_MBRX_subscriber sub;

  All_Lanes_LFSR_MBRX_env_cfg_obj cfg;
  All_Lanes_LFSR_MBRX_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(All_Lanes_LFSR_MBRX_sequence_item) All_Lanes_LFSR_MBRX_env_aport;

  function new(string name = "All_Lanes_LFSR_MBRX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    All_Lanes_LFSR_MBRX_env_aport = new("All_Lanes_LFSR_MBRX_env_aport", this);

    if (!uvm_config_db#(All_Lanes_LFSR_MBRX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_LFSR_MBRX_ENV", "All_Lanes_LFSR_MBRX_env_cfg_obj not found in config_db for All_Lanes_LFSR_MBRX_environment")

    if (cfg.All_Lanes_LFSR_MBRX_has_agent) begin
      agt_cfg = All_Lanes_LFSR_MBRX_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.All_Lanes_LFSR_MBRX_vif = cfg.All_Lanes_LFSR_MBRX_vif;
      agt_cfg.is_active = cfg.active_passive_agents["All_Lanes_LFSR_MBRX"];

      uvm_config_db#(All_Lanes_LFSR_MBRX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.All_Lanes_LFSR_MBRX_has_agent)
      agt = All_Lanes_LFSR_MBRX_agent::type_id::create("agt", this);

    if (cfg.All_Lanes_LFSR_MBRX_has_scoreboard)
      sb = All_Lanes_LFSR_MBRX_scoreboard::type_id::create("sb", this);

    if (cfg.All_Lanes_LFSR_MBRX_has_subscriber)
      sub = All_Lanes_LFSR_MBRX_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.All_Lanes_LFSR_MBRX_has_agent) begin
      if (cfg.All_Lanes_LFSR_MBRX_has_scoreboard)
        agt.agt_aport.connect(sb.sb_aimp);

      if (cfg.All_Lanes_LFSR_MBRX_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(All_Lanes_LFSR_MBRX_env_aport);
    end
  endfunction
endclass

`endif // ALL_LANES_LFSR_MBRX_ENVIRONMENT_SVH
