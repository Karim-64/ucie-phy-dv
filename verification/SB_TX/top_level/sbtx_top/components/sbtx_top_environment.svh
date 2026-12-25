`ifndef SBTX_TOP_ENVIRONMENT_SVH
`define SBTX_TOP_ENVIRONMENT_SVH

class sbtx_top_environment extends uvm_env;
  `uvm_component_utils(sbtx_top_environment)

  // main_env agents 
  sbtx_top_ctrl_agent ctrl_agt;
  sbtx_top_sbrx_sbinit_agent sbrx_sbinit_agt;
  sbtx_top_sbrx_comp_agent sbrx_comp_agt;
  sbtx_top_sb_serial_agent sb_serial_agt;

  // main_env components
  sbtx_top_scoreboard sb;
  sbtx_top_coverage cov;
  sbtx_top_vseqr vseqr;

  // sub_envs
  wr_control_sbtx_environment wr_control_env;
  FIFO_SBTX_environment fifo_env;
  Decoder_SBTX_environment decoder_env;
  pe_sbtx_environment pe_env;
  fsm_sbtx_environment fsm_env;

  // cfg_objects
  sbtx_top_env_cfg_obj cfg;
  sbtx_top_ctrl_agt_cfg_obj ctrl_agt_cfg;
  sbtx_top_sbrx_sbinit_agt_cfg_obj sbrx_sbinit_agt_cfg;
  sbtx_top_sbrx_comp_agt_cfg_obj sbrx_comp_agt_cfg;
  sbtx_top_sb_serial_agt_cfg_obj sb_serial_agt_cfg;

  // sub_env cfg_objects
  wr_control_sbtx_env_cfg_obj wr_control_env_cfg;
  FIFO_SBTX_env_cfg_obj       fifo_env_cfg;
  Decoder_SBTX_env_cfg_obj    decoder_env_cfg;
  pe_sbtx_env_cfg_obj         pe_env_cfg;
  fsm_sbtx_env_cfg_obj        fsm_env_cfg;

  function new(string name = "sbtx_top_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(sbtx_top_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_ENV", "sbtx_top_env_cfg_obj not found in config_db for sbtx_top_environment")

    // ---- ctrl Agent ----
    if (cfg.sbtx_top_has_ctrl_agent) begin
      ctrl_agt_cfg = sbtx_top_ctrl_agt_cfg_obj::type_id::create("ctrl_agt_cfg");
      ctrl_agt_cfg.sbtx_top_vif = cfg.ctrl_vif;
      ctrl_agt_cfg.is_active = cfg.active_passive_agents["ctrl"];
      ctrl_agt_cfg.sbtx_top_ctrl_has_monitor = 1;

      uvm_config_db#(sbtx_top_ctrl_agt_cfg_obj)::set(this, "ctrl_agt", "cfg", ctrl_agt_cfg);
      ctrl_agt = sbtx_top_ctrl_agent::type_id::create("ctrl_agt", this);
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

    // ---- sbrx_comp Agent ----
    if (cfg.sbtx_top_has_sbrx_comp_agent) begin
      sbrx_comp_agt_cfg = sbtx_top_sbrx_comp_agt_cfg_obj::type_id::create("sbrx_comp_agt_cfg");
      sbrx_comp_agt_cfg.sbtx_top_vif = cfg.sbrx_comp_vif;
      sbrx_comp_agt_cfg.is_active = cfg.active_passive_agents["sbrx_comp"];
      sbrx_comp_agt_cfg.sbtx_top_sbrx_comp_has_monitor = 1;

      uvm_config_db#(sbtx_top_sbrx_comp_agt_cfg_obj)::set(this, "sbrx_comp_agt", "cfg", sbrx_comp_agt_cfg);
      sbrx_comp_agt = sbtx_top_sbrx_comp_agent::type_id::create("sbrx_comp_agt", this);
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

    // ---- WR_Control_SBTX Sub-Env ----
    wr_control_env_cfg = wr_control_sbtx_env_cfg_obj::type_id::create("wr_control_env_cfg");
    wr_control_env_cfg.wr_control_sbtx_vif           = cfg.wr_control_vif;
    wr_control_env_cfg.active_passive_agents["wr_control_sbtx"] = UVM_ACTIVE;
    wr_control_env_cfg.wr_control_sbtx_has_agent     = 1'b1;
    wr_control_env_cfg.wr_control_sbtx_has_monitor   = 1'b1;
    wr_control_env_cfg.wr_control_sbtx_has_scoreboard = cfg.enable_ip_envs;
    wr_control_env_cfg.wr_control_sbtx_has_subscriber = cfg.enable_ip_envs;
    uvm_config_db#(wr_control_sbtx_env_cfg_obj)::set(this, "wr_control_env", "cfg", wr_control_env_cfg);
    wr_control_env = wr_control_sbtx_environment::type_id::create("wr_control_env", this);

    // ---- Decoder_SBTX Sub-Env (uirb REACTIVE + demux PASSIVE + sync fifo PASSIVE) ----
    decoder_env_cfg = Decoder_SBTX_env_cfg_obj::type_id::create("decoder_env_cfg");
    decoder_env_cfg.fifo_vif                        = cfg.decoder_fifo_vif;
    decoder_env_cfg.uirb_vif                        = cfg.decoder_uirb_vif;
    decoder_env_cfg.demux_vif                       = cfg.decoder_demux_vif;
    decoder_env_cfg.pe_vif                          = cfg.decoder_pe_vif;
    decoder_env_cfg.active_passive_agents["fifo"]   = UVM_PASSIVE;
    decoder_env_cfg.active_passive_agents["uirb"]   = UVM_ACTIVE;
    decoder_env_cfg.active_passive_agents["demux"]  = UVM_PASSIVE;
    decoder_env_cfg.active_passive_agents["pe"]     = UVM_PASSIVE;
    decoder_env_cfg.Decoder_SBTX_has_control_agent  = 1'b0;
    decoder_env_cfg.Decoder_SBTX_has_pe_agent       = 1'b1;
    decoder_env_cfg.Decoder_SBTX_has_fifo_agent     = 1'b1;
    decoder_env_cfg.Decoder_SBTX_has_uirb_agent     = 1'b1;
    decoder_env_cfg.Decoder_SBTX_has_demux_agent    = 1'b1;
    decoder_env_cfg.Decoder_SBTX_has_scoreboard     = cfg.enable_ip_envs;
    decoder_env_cfg.Decoder_SBTX_has_coverage       = cfg.enable_ip_envs;
    uvm_config_db#(Decoder_SBTX_env_cfg_obj)::set(this, "decoder_env", "cfg", decoder_env_cfg);
    decoder_env = Decoder_SBTX_environment::type_id::create("decoder_env", this);

    // ---- Priority_Encoder_SBTX Sub-Env (PHY REACTIVE + FIFO PASSIVE; D2D PASSIVE) ----
    pe_env_cfg = pe_sbtx_env_cfg_obj::type_id::create("pe_env_cfg");  
    pe_env_cfg.phy_vif                        = cfg.pe_phy_vif;
    pe_env_cfg.d2d_vif                        = cfg.pe_d2d_vif;
    pe_env_cfg.fifo_vif                       = cfg.pe_fifo_vif;
    pe_env_cfg.active_passive_agents["PHY"]   = UVM_ACTIVE;
    pe_env_cfg.active_passive_agents["D2D"]   = UVM_PASSIVE;
    pe_env_cfg.active_passive_agents["FIFO"]  = UVM_PASSIVE;
    pe_env_cfg.pe_sbtx_has_D2D_agent          = 1'b1;
    pe_env_cfg.pe_sbtx_has_PHY_agent          = 1'b1;
    pe_env_cfg.pe_sbtx_has_FIFO_agent         = 1'b1;
    pe_env_cfg.pe_sbtx_has_scoreboard         = cfg.enable_ip_envs;
    pe_env_cfg.pe_sbtx_has_subscriber         = cfg.enable_ip_envs;
    uvm_config_db#(pe_sbtx_env_cfg_obj)::set(this, "pe_env", "cfg", pe_env_cfg);
    pe_env = pe_sbtx_environment::type_id::create("pe_env", this);

    // ---- Passive Sub-Envs (C12 gated by cfg.enable_ip_envs) ----
    if (cfg.enable_ip_envs) begin
      fifo_env_cfg = FIFO_SBTX_env_cfg_obj::type_id::create("fifo_env_cfg");
      fifo_env_cfg.FIFO_SBTX_vif                   = cfg.fifo_vif;
      fifo_env_cfg.active_passive_agents["FIFO_SBTX"] = UVM_PASSIVE;
      fifo_env_cfg.FIFO_SBTX_has_agent             = 1'b1;
      fifo_env_cfg.FIFO_SBTX_has_monitor           = 1'b1;
      fifo_env_cfg.FIFO_SBTX_has_scoreboard        = 1'b1;
      fifo_env_cfg.FIFO_SBTX_has_subscriber        = 1'b1;
      uvm_config_db#(FIFO_SBTX_env_cfg_obj)::set(this, "fifo_env", "cfg", fifo_env_cfg);
      fifo_env = FIFO_SBTX_environment::type_id::create("fifo_env", this);

      fsm_env_cfg = fsm_sbtx_env_cfg_obj::type_id::create("fsm_env_cfg");
      fsm_env_cfg.fsm_sbtx_vif                   = cfg.fsm_vif;
      fsm_env_cfg.active_passive_agents["fsm_sbtx"] = UVM_PASSIVE;
      fsm_env_cfg.fsm_sbtx_has_agent             = 1'b1;
      fsm_env_cfg.fsm_sbtx_has_monitor           = 1'b1;
      fsm_env_cfg.fsm_sbtx_has_scoreboard        = 1'b1;
      fsm_env_cfg.fsm_sbtx_has_subscriber        = 1'b1;
      uvm_config_db#(fsm_sbtx_env_cfg_obj)::set(this, "fsm_env", "cfg", fsm_env_cfg);
      fsm_env = fsm_sbtx_environment::type_id::create("fsm_env", this);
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
    // Control agent
    if (cfg.sbtx_top_has_ctrl_agent && cfg.active_passive_agents["ctrl"] == UVM_ACTIVE)
      vseqr.ctrl_seqr = ctrl_agt.seqr;
    
    // SBRX_SBINIT agent
    if (cfg.sbtx_top_has_sbrx_sbinit_agent && cfg.active_passive_agents["sbrx_sbinit"] == UVM_ACTIVE)
      vseqr.sbrx_sbinit_seqr = sbrx_sbinit_agt.seqr;

    // WR_CONTROL_SBTX sub-env
    if(wr_control_env_cfg.active_passive_agents["wr_control_sbtx"] == UVM_ACTIVE) begin 
      vseqr.wr_control_seqr = wr_control_env.agt.seqr;
    end

    // Decoder_SBTX sub-env
    if(decoder_env_cfg.active_passive_agents["uirb"] == UVM_ACTIVE) begin 
      vseqr.decoder_uirb_seqr = decoder_env.uirb_agt.seqr;
    end

    // Priority_Encoder_SBTX sub-env
    if(pe_env_cfg.active_passive_agents["PHY"] == UVM_ACTIVE) begin
      vseqr.pe_phy_seqr = pe_env.PHY_agt.seqr;
    end 

    // Connect agents to scoreboard
    if (cfg.sbtx_top_has_scoreboard) begin
      if (cfg.sbtx_top_has_ctrl_agent)
        ctrl_agt.agt_aport.connect(sb.sb_ctrl_mon_aexport);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent)
        sbrx_sbinit_agt.agt_aport.connect(sb.sb_sbrx_mon_aexport);
      if (cfg.sbtx_top_has_sbrx_comp_agent)
        sbrx_comp_agt.agt_aport.connect(sb.sb_sbrx_comp_mon_aexport);
      if (cfg.sbtx_top_has_sb_serial_agent)
        sb_serial_agt.agt_aport.connect(sb.sb_sb_serial_mon_aexport);
      wr_control_env.wr_control_sbtx_pkt_aport.connect(sb.sb_wr_control_pkt_aexport);
      decoder_env.decoder_uirb_aport.connect(sb.sb_uirb_mon_aexport);

      // Connect master sequencers directly to top scoreboard
      if (cfg.sbtx_top_has_ctrl_agent && cfg.active_passive_agents["ctrl"] == UVM_ACTIVE)
        ctrl_agt.agt_seqr_aport.connect(sb.sb_ctrl_seqr_aexport);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent && cfg.active_passive_agents["sbrx_sbinit"] == UVM_ACTIVE)
        sbrx_sbinit_agt.agt_seqr_aport.connect(sb.sb_sbrx_sbinit_seqr_aexport);
      decoder_env.decoder_uirb_seqr_aport.connect(sb.sb_dec_uirb_seqr_aexport);
      pe_env.pe_phy_seqr_aport.connect(sb.sb_pe_phy_seqr_aexport);
    end

    // Connect agents to coverage collector
    if (cfg.sbtx_top_has_coverage) begin
      if (cfg.sbtx_top_has_ctrl_agent)
        ctrl_agt.agt_aport.connect(cov.ctrl_imp);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent)
        sbrx_sbinit_agt.agt_aport.connect(cov.sbrx_sbinit_imp);
      if (cfg.sbtx_top_has_sbrx_comp_agent)
        sbrx_comp_agt.agt_aport.connect(cov.sbrx_comp_imp);
    end

    // Connect master monitors to slaves scoreboards
    if (cfg.enable_ip_envs) begin
      wr_control_env.wr_control_sbtx_env_aport.connect(fifo_env.FIFO_WR_Control_SBTX_aexport);
      decoder_env.decoder_fifo_aport.connect(fifo_env.FIFO_Decoder_SBTX_aexport);
      fifo_env.FIFO_Decoder_SBTX_aport.connect(decoder_env.Decoder_FIFO_SBTX_aexport);
      decoder_env.decoder_pe_aport.connect(pe_env.PE_Decoder_pe_aexport);
      decoder_env.decoder_demux_aport.connect(pe_env.PE_Decoder_demux_aexport);
      pe_env.PE_Decoder_d2d_aport.connect(decoder_env.Decoder_PE_d2d_aexport);
      if (cfg.sbtx_top_has_sbrx_sbinit_agent)
        sbrx_sbinit_agt.agt_aport.connect(fsm_env.fsm_sbrx_sbinit_aexport);
      if (cfg.sbtx_top_has_ctrl_agent)
        ctrl_agt.agt_aport.connect(decoder_env.Decoder_CTRL_aexport);
    end
  endfunction
endclass

`endif // SBTX_TOP_ENVIRONMENT_SVH