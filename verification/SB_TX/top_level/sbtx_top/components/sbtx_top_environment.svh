`ifndef SBTX_TOP_ENVIRONMENT_SVH
`define SBTX_TOP_ENVIRONMENT_SVH

class sbtx_top_environment extends uvm_env;
  `uvm_component_utils(sbtx_top_environment)

  sbtx_top_ctrl_mod_agent ctrl_mod_agt;
  sbtx_top_sbrx_sbinit_agent sbrx_sbinit_agt;
  sbtx_top_sb_serial_agent sb_serial_agt;
  sbtx_top_scoreboard sb;
  sbtx_top_coverage cov;
  sbtx_top_vseqr vseqr;

  sbtx_top_env_cfg_obj cfg;
  sbtx_top_ctrl_mod_agt_cfg_obj ctrl_mod_agt_cfg;
  sbtx_top_sbrx_sbinit_agt_cfg_obj sbrx_sbinit_agt_cfg;
  sbtx_top_sb_serial_agt_cfg_obj sb_serial_agt_cfg;

  function new(string name = "sbtx_top_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(sbtx_top_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_ENV", "sbtx_top_env_cfg_obj not found in config_db for sbtx_top_environment")

    // ---- ctrl_mod Agent ----
    if (cfg.sbtx_top_has_ctrl_mod_agent) begin
      ctrl_mod_agt_cfg = sbtx_top_ctrl_mod_agt_cfg_obj::type_id::create("ctrl_mod_agt_cfg");
      ctrl_mod_agt_cfg.sbtx_top_vif = cfg.ctrl_mod_vif;
      ctrl_mod_agt_cfg.is_active = cfg.active_passive_agents["ctrl_mod"];
      ctrl_mod_agt_cfg.sbtx_top_ctrl_mod_has_monitor = 1;

      uvm_config_db#(sbtx_top_ctrl_mod_agt_cfg_obj)::set(this, "ctrl_mod_agt", "cfg", ctrl_mod_agt_cfg);
      ctrl_mod_agt = sbtx_top_ctrl_mod_agent::type_id::create("ctrl_mod_agt", this);
    end

    // ---- sbrx_sbinit Agent ----
    if (cfg.sbtx_top_has_sbrx_sbinit_agent) begin
      sbrx_sbinit_agt_cfg = sbtx_top_sbrx_sbinit_agt_cfg_obj::type_id::create("sbrx_sbinit_agt_cfg");
      sbrx_sbinit_agt_cfg.sbtx_top_vif = cfg.sbrx_sbinit_vif;
      sbrx_sbinit_agt_cfg.is_active = cfg.active_passive_agents["sbrx_sbinit"];
      sbrx_sbinit_agt_cfg.sbtx_top_sbrx_sbinit_has_monitor = 1;

      uvm_config_db#(sbtx_top_sbrx_sbinit_agt_cfg_obj)::set(this, "sbrx_sbinit_agt", "cfg", sbrx_sbinit_agt_cfg);
      sbrx_sbinit_agt = sbtx_top_sbrx_sbinit_agent::type_id::create("sbrx_sbinit_agt", this);
    end

    // ---- sb_serial Agent ----
    if (cfg.sbtx_top_has_sb_serial_agent) begin
      sb_serial_agt_cfg = sbtx_top_sb_serial_agt_cfg_obj::type_id::create("sb_serial_agt_cfg");
      sb_serial_agt_cfg.sbtx_top_vif = cfg.sb_serial_vif;
      sb_serial_agt_cfg.is_active = cfg.active_passive_agents["sb_serial"];
      sb_serial_agt_cfg.sbtx_top_sb_serial_has_monitor = 1;

      uvm_config_db#(sbtx_top_sb_serial_agt_cfg_obj)::set(this, "sb_serial_agt", "cfg", sb_serial_agt_cfg);
      sb_serial_agt = sbtx_top_sb_serial_agent::type_id::create("sb_serial_agt", this);
    end

    // ---- Scoreboard ----
    if (cfg.sbtx_top_has_scoreboard)
      sb = sbtx_top_scoreboard::type_id::create("sb", this);

    // ---- Coverage Collector ----
    if (cfg.sbtx_top_has_coverage)
      cov = sbtx_top_coverage::type_id::create("cov", this);

    // ---- Virtual Sequencer ----
    vseqr = sbtx_top_vseqr::type_id::create("vseqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect virtual sequencer handles
    if (cfg.sbtx_top_has_ctrl_mod_agent && cfg.active_passive_agents["ctrl_mod"] == UVM_ACTIVE)
      vseqr.ctrl_mod_seqr = ctrl_mod_agt.seqr;
    if (cfg.sbtx_top_has_sbrx_sbinit_agent && cfg.active_passive_agents["sbrx_sbinit"] == UVM_ACTIVE)
      vseqr.sbrx_sbinit_seqr = sbrx_sbinit_agt.seqr;

    // Connect agents to scoreboard
    if (cfg.sbtx_top_has_scoreboard) begin
      if (cfg.sbtx_top_has_ctrl_mod_agent)
        ctrl_mod_agt.agt_aport.connect(sb.sb_ctrl_mod_aexport);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent)
        sbrx_sbinit_agt.agt_aport.connect(sb.sb_sbrx_sbinit_aexport);
      if (cfg.sbtx_top_has_sb_serial_agent)
        sb_serial_agt.agt_aport.connect(sb.sb_sb_serial_aexport);
    end

    // Connect agents to coverage collector
    if (cfg.sbtx_top_has_coverage) begin
      if (cfg.sbtx_top_has_ctrl_mod_agent)
        ctrl_mod_agt.agt_aport.connect(cov.ctrl_mod_imp);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent)
        sbrx_sbinit_agt.agt_aport.connect(cov.sbrx_sbinit_imp);
    end
  endfunction
endclass

`endif // SBTX_TOP_ENVIRONMENT_SVH
