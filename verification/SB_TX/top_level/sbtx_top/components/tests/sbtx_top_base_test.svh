`ifndef SBTX_TOP_BASE_TEST_SVH
`define SBTX_TOP_BASE_TEST_SVH

class sbtx_top_base_test extends uvm_test;
  `uvm_component_utils(sbtx_top_base_test)

  sbtx_top_environment env;
  sbtx_top_env_cfg_obj env_cfg;
  sbtx_top_vseq vseq;

  function new(string name = "sbtx_top_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = sbtx_top_env_cfg_obj::type_id::create("env_cfg");
    env_cfg.sbtx_top_has_ctrl_agent        = 1'b1;
    env_cfg.sbtx_top_has_sbrx_sbinit_agent = 1'b1;
    env_cfg.sbtx_top_has_sbrx_comp_agent   = 1'b1;
    env_cfg.sbtx_top_has_sb_serial_agent   = 1'b1;
    env_cfg.sbtx_top_has_scoreboard        = 1'b1;
    env_cfg.sbtx_top_has_coverage          = 1'b1;
    env_cfg.active_passive_agents["ctrl"]        = UVM_ACTIVE;
    env_cfg.active_passive_agents["sbrx_sbinit"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["sbrx_comp"]   = UVM_PASSIVE;
    env_cfg.active_passive_agents["sb_serial"]   = UVM_PASSIVE;
    env_cfg.enable_ip_envs                 = 1'b1;

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual sbtx_top_ctrl_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_CTRL_VIF", env_cfg.ctrl_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_CTRL_VIF not found in config_db")

    if (!uvm_config_db#(virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_SBRX_SBINIT_VIF", env_cfg.sbrx_sbinit_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_SBRX_SBINIT_VIF not found in config_db")

    if (!uvm_config_db#(virtual sbtx_top_sbrx_comp_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_SBRX_COMP_VIF", env_cfg.sbrx_comp_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_SBRX_COMP_VIF not found in config_db")

    if (!uvm_config_db#(virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_SB_SERIAL_VIF", env_cfg.sb_serial_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_SB_SERIAL_VIF not found in config_db")

    // Reused boundary sub-env VIFs (always active/reactive)
    if (!uvm_config_db#(virtual wr_control_sbtx_if#(NC))::get(this, "", "WR_CONTROL_SBTX_VIF", env_cfg.wr_control_vif))
      `uvm_fatal("SBTX_TOP_TEST", "WR_CONTROL_SBTX_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_uirb_if#(NC))::get(this, "", "DECODER_SBTX_UIRB_VIF", env_cfg.decoder_uirb_vif))
      `uvm_fatal("SBTX_TOP_TEST", "DECODER_SBTX_UIRB_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_fifo_if#(NC))::get(this, "", "DECODER_SBTX_FIFO_VIF", env_cfg.decoder_fifo_vif))
      `uvm_fatal("SBTX_TOP_TEST", "DECODER_SBTX_FIFO_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_pe_if#(NC))::get(this, "", "DECODER_SBTX_PE_VIF", env_cfg.decoder_pe_vif))
      `uvm_fatal("SBTX_TOP_TEST", "DECODER_SBTX_PE_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_demux_if#(NC))::get(this, "", "DECODER_SBTX_DEMUX_VIF", env_cfg.decoder_demux_vif))
      `uvm_fatal("SBTX_TOP_TEST", "DECODER_SBTX_DEMUX_VIF not found in config_db")

    if (!uvm_config_db#(virtual pe_sbtx_in_if#(DATA_WIDTH))::get(this, "", "PE_SBTX_PHY_VIF", env_cfg.pe_phy_vif))
      `uvm_fatal("SBTX_TOP_TEST", "PE_SBTX_PHY_VIF not found in config_db")

    // Passive white-box sub-env VIFs (including PE D2D passive agent)
    if (!uvm_config_db#(virtual pe_sbtx_in_if#(DATA_WIDTH))::get(this, "", "PE_SBTX_D2D_VIF", env_cfg.pe_d2d_vif))
      `uvm_fatal("SBTX_TOP_TEST", "PE_SBTX_D2D_VIF not found in config_db")

    if (!uvm_config_db#(virtual pe_sbtx_out_if#(DATA_WIDTH))::get(this, "", "PE_SBTX_FIFO_VIF", env_cfg.pe_fifo_vif))
      `uvm_fatal("SBTX_TOP_TEST", "PE_SBTX_FIFO_VIF not found in config_db")

    if (!uvm_config_db#(virtual FIFO_SBTX_if#(FIFO_WIDTH, FIFO_DEPTH))::get(this, "", "FIFO_SBTX_VIF", env_cfg.fifo_vif))
      `uvm_fatal("SBTX_TOP_TEST", "FIFO_SBTX_VIF not found in config_db")

    if (!uvm_config_db#(virtual fsm_sbtx_if)::get(this, "", "FSM_SBTX_VIF", env_cfg.fsm_vif))
      `uvm_fatal("SBTX_TOP_TEST", "FSM_SBTX_VIF not found in config_db")

    uvm_config_db#(sbtx_top_env_cfg_obj)::set(this, "env", "cfg", env_cfg);
    env = sbtx_top_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    vseq = sbtx_top_vseq::type_id::create("vseq");

    phase.raise_objection(this);
    vseq.start(env.vseqr);
    #4ns; // let the monitors capture the DUT response to the last stimulus
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_TOP_BASE_TEST_SVH