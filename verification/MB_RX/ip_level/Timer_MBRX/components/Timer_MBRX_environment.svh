`ifndef TIMER_MBRX_ENVIRONMENT_SVH
`define TIMER_MBRX_ENVIRONMENT_SVH

class Timer_MBRX_environment extends uvm_env;
  `uvm_component_utils(Timer_MBRX_environment)

  Timer_MBRX_agent agt;
  Timer_MBRX_scoreboard sb;
  Timer_MBRX_subscriber sub;

  Timer_MBRX_env_cfg_obj cfg;
  Timer_MBRX_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(Timer_MBRX_sequence_item) Timer_MBRX_env_aport;

  function new(string name = "Timer_MBRX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    Timer_MBRX_env_aport = new("Timer_MBRX_env_aport", this);

    if (!uvm_config_db#(Timer_MBRX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TIMER_MBRX_ENV", "Timer_MBRX_env_cfg_obj not found in config_db for Timer_MBRX_environment")

    if (cfg.Timer_MBRX_has_agent) begin
      agt_cfg = Timer_MBRX_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.Timer_MBRX_vif = cfg.Timer_MBRX_vif;
      agt_cfg.is_active = cfg.active_passive_agents["Timer_MBRX"];

      uvm_config_db#(Timer_MBRX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.Timer_MBRX_has_agent)
      agt = Timer_MBRX_agent::type_id::create("agt", this);

    if (cfg.Timer_MBRX_has_scoreboard)
      sb = Timer_MBRX_scoreboard::type_id::create("sb", this);

    if (cfg.Timer_MBRX_has_subscriber)
      sub = Timer_MBRX_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.Timer_MBRX_has_agent) begin
      if (cfg.Timer_MBRX_has_scoreboard)
        agt.agt_aport.connect(sb.exp);

      if (cfg.Timer_MBRX_has_subscriber)
        agt.agt_aport.connect(sub.exp);

      agt.agt_aport.connect(Timer_MBRX_env_aport);
    end
  endfunction
endclass

`endif // TIMER_MBRX_ENVIRONMENT_SVH
