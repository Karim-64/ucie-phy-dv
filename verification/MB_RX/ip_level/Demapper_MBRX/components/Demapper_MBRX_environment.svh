`ifndef DEMAPPER_MBRX_ENVIRONMENT_SVH
`define DEMAPPER_MBRX_ENVIRONMENT_SVH

class Demapper_MBRX_environment extends uvm_env;
  `uvm_component_utils(Demapper_MBRX_environment)

  Demapper_MBRX_MB_agent MB_agt;
  Demapper_MBRX_LCLK_agent LCLK_agt;
  Demapper_MBRX_scoreboard sb;
  Demapper_MBRX_coverage cov;
  Demapper_MBRX_vseqr vseqr;

  Demapper_MBRX_env_cfg_obj cfg;
  Demapper_MBRX_MB_agt_cfg_obj MB_agt_cfg;
  Demapper_MBRX_LCLK_agt_cfg_obj LCLK_agt_cfg;

  // envs 
  async_fifo_mbrx_environment fifo_env;
  Timer_MBRX_environment timer_env;
  toggle_synchronizer_environment sync_env0;
  toggle_synchronizer_environment sync_env1;
  toggle_synchronizer_environment sync_env2;
  wr_control_environment cntl_env;

  // cfg of envs
  async_fifo_mbrx_env_cfg_obj fifo_cfg;
  Timer_MBRX_env_cfg_obj timer_cfg;
  toggle_synchronizer_env_cfg_obj sync_cfg0;
  toggle_synchronizer_env_cfg_obj sync_cfg1;
  toggle_synchronizer_env_cfg_obj sync_cfg2;
  wr_control_env_cfg_obj ctrl_cfg;


  function new(string name = "Demapper_MBRX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Demapper_MBRX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "Demapper_MBRX_env_cfg_obj not found in config_db for Demapper_MBRX_environment")

    // ---- MB Agent ----
    if (cfg.Demapper_MBRX_has_MB_agent) begin
      MB_agt_cfg = Demapper_MBRX_MB_agt_cfg_obj::type_id::create("MB_agt_cfg");
      MB_agt_cfg.Demapper_MBRX_vif = cfg.mb_vif;
      MB_agt_cfg.is_active = cfg.active_passive_agents["MB"];
      MB_agt_cfg.Demapper_MBRX_MB_has_monitor = 1;

      uvm_config_db#(Demapper_MBRX_MB_agt_cfg_obj)::set(this, "MB_agt", "cfg", MB_agt_cfg);
      MB_agt = Demapper_MBRX_MB_agent::type_id::create("MB_agt", this);
    end

    // ---- LCLK Agent ----
    if (cfg.Demapper_MBRX_has_LCLK_agent) begin
      LCLK_agt_cfg = Demapper_MBRX_LCLK_agt_cfg_obj::type_id::create("LCLK_agt_cfg");
      LCLK_agt_cfg.Demapper_MBRX_vif = cfg.lclk_vif;
      LCLK_agt_cfg.is_active = cfg.active_passive_agents["LCLK"];
      LCLK_agt_cfg.Demapper_MBRX_LCLK_has_monitor = 1;

      uvm_config_db#(Demapper_MBRX_LCLK_agt_cfg_obj)::set(this, "LCLK_agt", "cfg", LCLK_agt_cfg);
      LCLK_agt = Demapper_MBRX_LCLK_agent::type_id::create("LCLK_agt", this);
    end

    // ---- Scoreboard ----
    if (cfg.Demapper_MBRX_has_scoreboard)
      sb = Demapper_MBRX_scoreboard::type_id::create("sb", this);

    // ---- Coverage Collector ----
    if (cfg.Demapper_MBRX_has_coverage)
      cov = Demapper_MBRX_coverage::type_id::create("cov", this);

    // ---- Virtual Sequencer ----
    vseqr = Demapper_MBRX_vseqr::type_id::create("vseqr", this);


    // ---- FIFO env (passive) ----
    fifo_cfg = async_fifo_mbrx_env_cfg_obj::type_id::create("fifo_cfg");
    if (!uvm_config_db#(virtual async_fifo_mbrx_if#(W_D_SIZE, R_D_SIZE_Bytes))::get(this, "", "ASYNC_FIFO_MBRX_VIF", fifo_cfg.async_fifo_mbrx_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "ASYNC_FIFO_MBRX_VIF not found in config_db")
    fifo_cfg.async_fifo_mbrx_has_scoreboard = 1;
    fifo_cfg.async_fifo_mbrx_has_subscriber = 1;
    fifo_cfg.async_fifo_mbrx_has_agent = 1;
    fifo_cfg.async_fifo_mbrx_has_monitor = 1;
    fifo_cfg.active_passive_agents["async_fifo_mbrx_read"]  = UVM_PASSIVE;
    fifo_cfg.active_passive_agents["async_fifo_mbrx_write"] = UVM_PASSIVE;
    uvm_config_db#(async_fifo_mbrx_env_cfg_obj)::set(this, "fifo_env", "cfg", fifo_cfg);
    fifo_env = async_fifo_mbrx_environment::type_id::create("fifo_env", this);

    // ---- Timer env (passive) ----
    timer_cfg = Timer_MBRX_env_cfg_obj::type_id::create("timer_cfg");
    if (!uvm_config_db#(virtual Timer_MBRX_if#(NO_OF_CYCLES))::get(this, "", "TIMER_MBRX_VIF", timer_cfg.Timer_MBRX_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TIMER_MBRX_VIF not found in config_db")
    timer_cfg.Timer_MBRX_has_scoreboard = 1;
    timer_cfg.Timer_MBRX_has_subscriber = 1;
    timer_cfg.Timer_MBRX_has_agent = 1;
    timer_cfg.Timer_MBRX_has_monitor = 1;
    timer_cfg.active_passive_agents["Timer_MBRX"] = UVM_PASSIVE;
    uvm_config_db#(Timer_MBRX_env_cfg_obj)::set(this, "timer_env", "cfg", timer_cfg);
    timer_env = Timer_MBRX_environment::type_id::create("timer_env", this);

    // ---- WR Control env (passive) ----
    ctrl_cfg = wr_control_env_cfg_obj::type_id::create("ctrl_cfg");
    if (!uvm_config_db#(virtual wr_control_if#(W_D_SIZE, WIDTH_DEGRADE_LENGTH))::get(this, "", "WR_CONTROL_VIF", ctrl_cfg.wr_control_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "WR_CONTROL_VIF not found in config_db")
    ctrl_cfg.wr_control_has_scoreboard = 1;
    ctrl_cfg.wr_control_has_subscriber = 1;
    ctrl_cfg.wr_control_has_agent = 1;
    ctrl_cfg.wr_control_has_monitor = 1;
    ctrl_cfg.active_passive_agents["wr_control"] = UVM_PASSIVE;
    uvm_config_db#(wr_control_env_cfg_obj)::set(this, "cntl_env", "cfg", ctrl_cfg);
    cntl_env = wr_control_environment::type_id::create("cntl_env", this);

    // ---- Toggle-sync env 0 (passive) ----
    sync_cfg0 = toggle_synchronizer_env_cfg_obj::type_id::create("sync_cfg0");
    if (!uvm_config_db#(virtual toggle_synchronizer_fast_if#())::get(this, "", "TOGGLE_SYNC0_FAST_VIF", sync_cfg0.toggle_synchronizer_fast_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC0_FAST_VIF not found in config_db")
    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if#())::get(this, "", "TOGGLE_SYNC0_SLOW_VIF", sync_cfg0.toggle_synchronizer_slow_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC0_SLOW_VIF not found in config_db")
    sync_cfg0.toggle_synchronizer_has_scoreboard = 1;
    sync_cfg0.toggle_synchronizer_has_subscriber = 1;
    sync_cfg0.toggle_synchronizer_fast_has_agent = 1;
    sync_cfg0.toggle_synchronizer_slow_has_agent = 1;
    sync_cfg0.fast_active_passive_agents = UVM_PASSIVE;
    sync_cfg0.slow_active_passive_agents = UVM_PASSIVE;
    uvm_config_db#(toggle_synchronizer_env_cfg_obj)::set(this, "sync_env0", "cfg", sync_cfg0);
    sync_env0 = toggle_synchronizer_environment::type_id::create("sync_env0", this);

    // ---- Toggle-sync env 1 (passive) ----
    sync_cfg1 = toggle_synchronizer_env_cfg_obj::type_id::create("sync_cfg1");
    if (!uvm_config_db#(virtual toggle_synchronizer_fast_if#())::get(this, "", "TOGGLE_SYNC1_FAST_VIF", sync_cfg1.toggle_synchronizer_fast_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC1_FAST_VIF not found in config_db")
    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if#())::get(this, "", "TOGGLE_SYNC1_SLOW_VIF", sync_cfg1.toggle_synchronizer_slow_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC1_SLOW_VIF not found in config_db")
    sync_cfg1.toggle_synchronizer_has_scoreboard = 1;
    sync_cfg1.toggle_synchronizer_has_subscriber = 1;
    sync_cfg1.toggle_synchronizer_fast_has_agent = 1;
    sync_cfg1.toggle_synchronizer_slow_has_agent = 1;
    sync_cfg1.fast_active_passive_agents = UVM_PASSIVE;
    sync_cfg1.slow_active_passive_agents = UVM_PASSIVE;
    uvm_config_db#(toggle_synchronizer_env_cfg_obj)::set(this, "sync_env1", "cfg", sync_cfg1);
    sync_env1 = toggle_synchronizer_environment::type_id::create("sync_env1", this);

    // ---- Toggle-sync env 2 (passive) ----
    sync_cfg2 = toggle_synchronizer_env_cfg_obj::type_id::create("sync_cfg2");
    if (!uvm_config_db#(virtual toggle_synchronizer_fast_if#())::get(this, "", "TOGGLE_SYNC2_FAST_VIF", sync_cfg2.toggle_synchronizer_fast_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC2_FAST_VIF not found in config_db")
    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if#())::get(this, "", "TOGGLE_SYNC2_SLOW_VIF", sync_cfg2.toggle_synchronizer_slow_vif))
      `uvm_fatal("DEMAPPER_MBRX_ENV", "TOGGLE_SYNC2_SLOW_VIF not found in config_db")
    sync_cfg2.toggle_synchronizer_has_scoreboard = 1;
    sync_cfg2.toggle_synchronizer_has_subscriber = 1;
    sync_cfg2.toggle_synchronizer_fast_has_agent = 1;
    sync_cfg2.toggle_synchronizer_slow_has_agent = 1;
    sync_cfg2.fast_active_passive_agents = UVM_PASSIVE;
    sync_cfg2.slow_active_passive_agents = UVM_PASSIVE;
    uvm_config_db#(toggle_synchronizer_env_cfg_obj)::set(this, "sync_env2", "cfg", sync_cfg2);
    sync_env2 = toggle_synchronizer_environment::type_id::create("sync_env2", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect virtual sequencer handles
    if (cfg.Demapper_MBRX_has_MB_agent && cfg.active_passive_agents["MB"] == UVM_ACTIVE)
      vseqr.MB_seqr = MB_agt.seqr;
    if (cfg.Demapper_MBRX_has_LCLK_agent && cfg.active_passive_agents["LCLK"] == UVM_ACTIVE)
      vseqr.LCLK_seqr = LCLK_agt.seqr;

    // Connect agents to scoreboard
    if (cfg.Demapper_MBRX_has_scoreboard) begin
      if (cfg.Demapper_MBRX_has_MB_agent)
        MB_agt.agt_aport.connect(sb.sb_mb_aexport);
      if (cfg.Demapper_MBRX_has_LCLK_agent)
        LCLK_agt.agt_aport.connect(sb.sb_lclk_aexport);
    end

    // Connect agents to coverage collector
    if (cfg.Demapper_MBRX_has_coverage) begin
      if (cfg.Demapper_MBRX_has_MB_agent)
        MB_agt.agt_aport.connect(cov.mb_imp);
      if (cfg.Demapper_MBRX_has_LCLK_agent)
        LCLK_agt.agt_aport.connect(cov.lclk_imp);
    end
  endfunction
endclass

`endif // DEMAPPER_MBRX_ENVIRONMENT_SVH
