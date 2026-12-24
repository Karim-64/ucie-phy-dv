`ifndef FIFO_SBTX_ENVIRONMENT_SVH
`define FIFO_SBTX_ENVIRONMENT_SVH

class FIFO_SBTX_environment extends uvm_env;
  `uvm_component_utils(FIFO_SBTX_environment)

  FIFO_SBTX_agent agt;
  FIFO_SBTX_scoreboard sb;
  FIFO_SBTX_subscriber sub;

  FIFO_SBTX_env_cfg_obj cfg;
  FIFO_SBTX_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(FIFO_SBTX_sequence_item) FIFO_SBTX_env_aport;
  uvm_analysis_port#(FIFO_SBTX_sequence_item) FIFO_WR_Control_SBTX_aport;

  function new(string name = "FIFO_SBTX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    FIFO_SBTX_env_aport = new("FIFO_SBTX_env_aport", this);
    FIFO_WR_Control_SBTX_aport = new("FIFO_WR_Control_SBTX_aport", this);
    if (!uvm_config_db#(FIFO_SBTX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FIFO_SBTX_ENV", "FIFO_SBTX_env_cfg_obj not found in config_db for FIFO_SBTX_environment")

    if (cfg.FIFO_SBTX_has_agent) begin
      agt_cfg = FIFO_SBTX_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.FIFO_SBTX_vif = cfg.FIFO_SBTX_vif;
      agt_cfg.is_active = cfg.active_passive_agents["FIFO_SBTX"];

      uvm_config_db#(FIFO_SBTX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.FIFO_SBTX_has_agent)
      agt = FIFO_SBTX_agent::type_id::create("agt", this);

    if (cfg.FIFO_SBTX_has_scoreboard)
      sb = FIFO_SBTX_scoreboard::type_id::create("sb", this);

    if (cfg.FIFO_SBTX_has_subscriber)
      sub = FIFO_SBTX_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.FIFO_SBTX_has_agent) begin
      if (cfg.FIFO_SBTX_has_scoreboard)
        agt.agt_aport.connect(sb.sb_aexp);

      if (cfg.FIFO_SBTX_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(FIFO_SBTX_env_aport);
    end
  endfunction
endclass

`endif // FIFO_SBTX_ENVIRONMENT_SVH
