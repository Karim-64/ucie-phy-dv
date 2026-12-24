`ifndef DECODER_SBTX_ENVIRONMENT_SVH
`define DECODER_SBTX_ENVIRONMENT_SVH

class Decoder_SBTX_environment extends uvm_env;
  `uvm_component_utils(Decoder_SBTX_environment)

  Decoder_SBTX_control_agent control_agt;
  Decoder_SBTX_fifo_agent fifo_agt;
  Decoder_SBTX_uirb_agent uirb_agt;
  Decoder_SBTX_pe_agent pe_agt;
  Decoder_SBTX_demux_agent demux_agt;
  Decoder_SBTX_scoreboard sb;
  Decoder_SBTX_coverage cov;
  Decoder_SBTX_vseqr vseqr;

  Decoder_SBTX_env_cfg_obj cfg;
  Decoder_SBTX_control_agt_cfg_obj control_agt_cfg;
  Decoder_SBTX_fifo_agt_cfg_obj fifo_agt_cfg;
  Decoder_SBTX_uirb_agt_cfg_obj uirb_agt_cfg;
  Decoder_SBTX_pe_agt_cfg_obj pe_agt_cfg;
  Decoder_SBTX_demux_agt_cfg_obj demux_agt_cfg;

  uvm_analysis_port#(Decoder_SBTX_fifo_sequence_item) decoder_fifo_aport;
  uvm_analysis_port#(Decoder_SBTX_pe_sequence_item) decoder_pe_aport;
  uvm_analysis_port#(Decoder_SBTX_demux_sequence_item) decoder_demux_aport;
  uvm_analysis_port#(Decoder_SBTX_uirb_sequence_item) decoder_uirb_aport;
  uvm_analysis_port#(Decoder_SBTX_uirb_sequence_item) decoder_uirb_seqr_aport;
  uvm_analysis_export#(FIFO_SBTX_sequence_item) Decoder_FIFO_SBTX_aexport;
  uvm_analysis_export#(pe_sbtx_D2D_sequence_item) Decoder_PE_d2d_aexport;
  uvm_analysis_export#(sbtx_top_ctrl_sequence_item) Decoder_CTRL_aexport;

  function new(string name = "Decoder_SBTX_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    decoder_fifo_aport = new("decoder_fifo_aport", this);
    decoder_pe_aport = new("decoder_pe_aport", this);
    decoder_demux_aport = new("decoder_demux_aport", this);
    decoder_uirb_aport = new("decoder_uirb_aport", this);
    decoder_uirb_seqr_aport = new("decoder_uirb_seqr_aport", this);
    Decoder_FIFO_SBTX_aexport = new("Decoder_FIFO_SBTX_aexport", this);
    Decoder_PE_d2d_aexport = new("Decoder_PE_d2d_aexport", this);
    Decoder_CTRL_aexport = new("Decoder_CTRL_aexport", this);

    if (!uvm_config_db#(Decoder_SBTX_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_ENV", "Decoder_SBTX_env_cfg_obj not found in config_db for Decoder_SBTX_environment")

    // ---- control Agent ----
    if (cfg.Decoder_SBTX_has_control_agent) begin
      control_agt_cfg = Decoder_SBTX_control_agt_cfg_obj::type_id::create("control_agt_cfg");
      control_agt_cfg.Decoder_SBTX_vif = cfg.control_vif;
      control_agt_cfg.is_active = cfg.active_passive_agents["control"];
      control_agt_cfg.Decoder_SBTX_control_has_monitor = 1;

      uvm_config_db#(Decoder_SBTX_control_agt_cfg_obj)::set(this, "control_agt", "cfg", control_agt_cfg);
      control_agt = Decoder_SBTX_control_agent::type_id::create("control_agt", this);
    end

    // ---- fifo Agent ----
    if (cfg.Decoder_SBTX_has_fifo_agent) begin
      fifo_agt_cfg = Decoder_SBTX_fifo_agt_cfg_obj::type_id::create("fifo_agt_cfg");
      fifo_agt_cfg.Decoder_SBTX_vif = cfg.fifo_vif;
      fifo_agt_cfg.is_active = cfg.active_passive_agents["fifo"];
      fifo_agt_cfg.Decoder_SBTX_fifo_has_monitor = 1;

      uvm_config_db#(Decoder_SBTX_fifo_agt_cfg_obj)::set(this, "fifo_agt", "cfg", fifo_agt_cfg);
      fifo_agt = Decoder_SBTX_fifo_agent::type_id::create("fifo_agt", this);
    end

    // ---- uirb Agent ----
    if (cfg.Decoder_SBTX_has_uirb_agent) begin
      uirb_agt_cfg = Decoder_SBTX_uirb_agt_cfg_obj::type_id::create("uirb_agt_cfg");
      uirb_agt_cfg.Decoder_SBTX_vif = cfg.uirb_vif;
      uirb_agt_cfg.is_active = cfg.active_passive_agents["uirb"];
      uirb_agt_cfg.Decoder_SBTX_uirb_has_monitor = 1;

      uvm_config_db#(Decoder_SBTX_uirb_agt_cfg_obj)::set(this, "uirb_agt", "cfg", uirb_agt_cfg);
      uirb_agt = Decoder_SBTX_uirb_agent::type_id::create("uirb_agt", this);
    end

    // ---- pe Agent ----
    if (cfg.Decoder_SBTX_has_pe_agent) begin
      pe_agt_cfg = Decoder_SBTX_pe_agt_cfg_obj::type_id::create("pe_agt_cfg");
      pe_agt_cfg.Decoder_SBTX_vif = cfg.pe_vif;
      pe_agt_cfg.is_active = cfg.active_passive_agents["pe"];
      pe_agt_cfg.Decoder_SBTX_pe_has_monitor = 1;

      uvm_config_db#(Decoder_SBTX_pe_agt_cfg_obj)::set(this, "pe_agt", "cfg", pe_agt_cfg);
      pe_agt = Decoder_SBTX_pe_agent::type_id::create("pe_agt", this);
    end

    // ---- demux Agent ----
    if (cfg.Decoder_SBTX_has_demux_agent) begin
      demux_agt_cfg = Decoder_SBTX_demux_agt_cfg_obj::type_id::create("demux_agt_cfg");
      demux_agt_cfg.Decoder_SBTX_vif = cfg.demux_vif;
      demux_agt_cfg.is_active = cfg.active_passive_agents["demux"];
      demux_agt_cfg.Decoder_SBTX_demux_has_monitor = 1;

      uvm_config_db#(Decoder_SBTX_demux_agt_cfg_obj)::set(this, "demux_agt", "cfg", demux_agt_cfg);
      demux_agt = Decoder_SBTX_demux_agent::type_id::create("demux_agt", this);
    end

    // ---- Scoreboard ----
    if (cfg.Decoder_SBTX_has_scoreboard)
      sb = Decoder_SBTX_scoreboard::type_id::create("sb", this);

    // ---- Coverage Collector ----
    if (cfg.Decoder_SBTX_has_coverage)
      cov = Decoder_SBTX_coverage::type_id::create("cov", this);

    // ---- Virtual Sequencer ----
    vseqr = Decoder_SBTX_vseqr::type_id::create("vseqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect virtual sequencer handles
    if (cfg.Decoder_SBTX_has_control_agent && cfg.active_passive_agents["control"] == UVM_ACTIVE)
      vseqr.control_seqr = control_agt.seqr;
    if (cfg.Decoder_SBTX_has_fifo_agent && cfg.active_passive_agents["fifo"] == UVM_ACTIVE)
      vseqr.fifo_seqr = fifo_agt.seqr;
    if (cfg.Decoder_SBTX_has_uirb_agent && cfg.active_passive_agents["uirb"] == UVM_ACTIVE)
      vseqr.uirb_seqr = uirb_agt.seqr;
    if (cfg.Decoder_SBTX_has_pe_agent && cfg.active_passive_agents["pe"] == UVM_ACTIVE)
      vseqr.pe_seqr = pe_agt.seqr;

    // Connect agents to scoreboard
    if (cfg.Decoder_SBTX_has_scoreboard) begin
      if (cfg.Decoder_SBTX_has_control_agent)
        control_agt.agt_aport.connect(sb.sb_control_aexport);
      if (cfg.Decoder_SBTX_has_fifo_agent)
        fifo_agt.agt_aport.connect(sb.sb_fifo_aexport);
      if (cfg.Decoder_SBTX_has_uirb_agent)
        uirb_agt.agt_aport.connect(sb.sb_uirb_aexport);
      if (cfg.Decoder_SBTX_has_pe_agent)
        pe_agt.agt_aport.connect(sb.sb_pe_aexport);
      if (cfg.Decoder_SBTX_has_demux_agent)
        demux_agt.agt_aport.connect(sb.sb_demux_aexport);
    end

    if (cfg.Decoder_SBTX_has_uirb_agent && cfg.Decoder_SBTX_has_demux_agent && cfg.active_passive_agents["uirb"] == UVM_ACTIVE)
      demux_agt.agt_aport.connect(uirb_agt.demux_agt_aexp);

    if (cfg.Decoder_SBTX_has_fifo_agent)
      fifo_agt.agt_aport.connect(decoder_fifo_aport);

    if (cfg.Decoder_SBTX_has_pe_agent)
      pe_agt.agt_aport.connect(decoder_pe_aport);

    if (cfg.Decoder_SBTX_has_demux_agent)
      demux_agt.agt_aport.connect(decoder_demux_aport);

    if (cfg.Decoder_SBTX_has_uirb_agent) begin
      uirb_agt.agt_aport.connect(decoder_uirb_aport);
      uirb_agt.agt_seqr_aport.connect(decoder_uirb_seqr_aport);
    end

    if (cfg.Decoder_SBTX_has_scoreboard) begin
      Decoder_FIFO_SBTX_aexport.connect(sb.sb_fifo_src_aexport);
      Decoder_PE_d2d_aexport.connect(sb.sb_pe_d2d_aexport);
      Decoder_CTRL_aexport.connect(sb.sb_top_ctrl_aexport);
    end

    if (cfg.Decoder_SBTX_has_coverage) begin
      Decoder_FIFO_SBTX_aexport.connect(cov.fifo_src_imp);
      Decoder_PE_d2d_aexport.connect(cov.pe_d2d_imp);
      Decoder_CTRL_aexport.connect(cov.top_ctrl_imp);
    end

    // Connect agents to coverage collector
    if (cfg.Decoder_SBTX_has_coverage) begin
      if (cfg.Decoder_SBTX_has_control_agent)
        control_agt.agt_aport.connect(cov.control_imp);
      if (cfg.Decoder_SBTX_has_fifo_agent)
        fifo_agt.agt_aport.connect(cov.fifo_imp);
      if (cfg.Decoder_SBTX_has_uirb_agent)
        uirb_agt.agt_aport.connect(cov.uirb_imp);
      if (cfg.Decoder_SBTX_has_pe_agent)
        pe_agt.agt_aport.connect(cov.pe_imp);
      if (cfg.Decoder_SBTX_has_demux_agent)
        demux_agt.agt_aport.connect(cov.demux_imp);
    end
  endfunction
endclass

`endif // DECODER_SBTX_ENVIRONMENT_SVH
