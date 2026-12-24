`ifndef FSM_SBTX_ENVIRONMENT_SVH
`define FSM_SBTX_ENVIRONMENT_SVH

class fsm_sbtx_environment extends uvm_env;
  `uvm_component_utils(fsm_sbtx_environment)

  fsm_sbtx_agent agt;
  fsm_sbtx_scoreboard sb;
  fsm_sbtx_subscriber sub;

  fsm_sbtx_env_cfg_obj cfg;
  fsm_sbtx_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(fsm_sbtx_sequence_item) fsm_sbtx_env_aport;
  uvm_analysis_export#(sbtx_top_sbrx_sbinit_sequence_item) fsm_sbrx_sbinit_aexport;

  function new(string name = "fsm_sbtx_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    fsm_sbtx_env_aport = new("fsm_sbtx_env_aport", this);
    fsm_sbrx_sbinit_aexport = new("fsm_sbrx_sbinit_aexport", this);

    if (!uvm_config_db#(fsm_sbtx_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FSM_SBTX_ENV", "fsm_sbtx_env_cfg_obj not found in config_db for fsm_sbtx_environment")

    if (cfg.fsm_sbtx_has_agent) begin
      agt_cfg = fsm_sbtx_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.fsm_sbtx_vif = cfg.fsm_sbtx_vif;
      agt_cfg.fifo_bfm_vif = cfg.fifo_bfm_vif;
      agt_cfg.is_active = cfg.active_passive_agents["fsm_sbtx"];

      uvm_config_db#(fsm_sbtx_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.fsm_sbtx_has_agent)
      agt = fsm_sbtx_agent::type_id::create("agt", this);

    if (cfg.fsm_sbtx_has_scoreboard)
      sb = fsm_sbtx_scoreboard::type_id::create("sb", this);

    if (cfg.fsm_sbtx_has_subscriber)
      sub = fsm_sbtx_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.fsm_sbtx_has_agent) begin
      if (cfg.fsm_sbtx_has_scoreboard)
        agt.agt_aport.connect(sb.sb_aexp);

      if (cfg.fsm_sbtx_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(fsm_sbtx_env_aport);
    end

    if (cfg.fsm_sbtx_has_scoreboard)
      fsm_sbrx_sbinit_aexport.connect(sb.sb_sbrx_aexp);

    if (cfg.fsm_sbtx_has_subscriber)
      fsm_sbrx_sbinit_aexport.connect(sub.sub_sbrx_aexp);
  endfunction
endclass

`endif // FSM_SBTX_ENVIRONMENT_SVH
