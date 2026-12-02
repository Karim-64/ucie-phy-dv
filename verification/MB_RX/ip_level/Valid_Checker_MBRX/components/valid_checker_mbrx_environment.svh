`ifndef VALID_CHECKER_MBRX_ENVIRONMENT_SVH
`define VALID_CHECKER_MBRX_ENVIRONMENT_SVH

class valid_checker_mbrx_environment extends uvm_env;
  `uvm_component_utils(valid_checker_mbrx_environment)

  valid_checker_mbrx_VC_agent VC_agt;
  valid_checker_mbrx_scoreboard sb;
  valid_checker_mbrx_coverage cov;
  valid_checker_mbrx_vseqr vseqr;

  valid_checker_mbrx_env_cfg_obj cfg;
  valid_checker_mbrx_VC_agt_cfg_obj VC_agt_cfg;

  function new(string name = "valid_checker_mbrx_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(valid_checker_mbrx_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALID_CHECKER_MBRX_ENV", "valid_checker_mbrx_env_cfg_obj not found in config_db for valid_checker_mbrx_environment")

    // ---- VC Agent ----
    if (cfg.valid_checker_mbrx_has_VC_agent) begin
      VC_agt_cfg = valid_checker_mbrx_VC_agt_cfg_obj::type_id::create("VC_agt_cfg");
      VC_agt_cfg.valid_checker_mbrx_vif = cfg.vc_vif;
      VC_agt_cfg.is_active = cfg.active_passive_agents["VC"];
      VC_agt_cfg.valid_checker_mbrx_VC_has_monitor = 1;

      uvm_config_db#(valid_checker_mbrx_VC_agt_cfg_obj)::set(this, "VC_agt", "cfg", VC_agt_cfg);
      VC_agt = valid_checker_mbrx_VC_agent::type_id::create("VC_agt", this);
    end

    // ---- Scoreboard ----
    if (cfg.valid_checker_mbrx_has_scoreboard)
      sb = valid_checker_mbrx_scoreboard::type_id::create("sb", this);

    // ---- Coverage Collector ----
    if (cfg.valid_checker_mbrx_has_coverage)
      cov = valid_checker_mbrx_coverage::type_id::create("cov", this);

    // ---- Virtual Sequencer ----
    vseqr = valid_checker_mbrx_vseqr::type_id::create("vseqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect virtual sequencer handles
    if (cfg.valid_checker_mbrx_has_VC_agent && cfg.active_passive_agents["VC"] == UVM_ACTIVE)
      vseqr.VC_seqr = VC_agt.seqr;

    // Connect agents to scoreboard
    if (cfg.valid_checker_mbrx_has_scoreboard) begin
      if (cfg.valid_checker_mbrx_has_VC_agent)
        VC_agt.agt_aport.connect(sb.sb_vc_aexport);
    end

    // Connect agents to coverage collector
    if (cfg.valid_checker_mbrx_has_coverage) begin
      if (cfg.valid_checker_mbrx_has_VC_agent)
        VC_agt.agt_aport.connect(cov.vc_imp);
    end
  endfunction
endclass

`endif // VALID_CHECKER_MBRX_ENVIRONMENT_SVH
