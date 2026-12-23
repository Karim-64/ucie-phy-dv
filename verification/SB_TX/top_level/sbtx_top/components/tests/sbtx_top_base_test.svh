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

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual sbtx_top_ctrl_mod_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_CTRL_MOD_VIF", env_cfg.ctrl_mod_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_CTRL_MOD_VIF not found in config_db")

    if (!uvm_config_db#(virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_SBRX_SBINIT_VIF", env_cfg.sbrx_sbinit_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_SBRX_SBINIT_VIF not found in config_db")

    if (!uvm_config_db#(virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH))::get(this, "", "SBTX_TOP_SB_SERIAL_VIF", env_cfg.sb_serial_vif))
      `uvm_fatal("SBTX_TOP_TEST", "SBTX_TOP_SB_SERIAL_VIF not found in config_db")

    // Assign all env_cfg members for the env
    env_cfg.sbtx_top_has_ctrl_mod_agent = 1;
    env_cfg.sbtx_top_has_sbrx_sbinit_agent = 1;
    env_cfg.sbtx_top_has_sb_serial_agent = 1;
    env_cfg.sbtx_top_has_scoreboard = 1;
    env_cfg.sbtx_top_has_coverage = 1;

    // Set agent active/passive modes
    env_cfg.active_passive_agents["ctrl_mod"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["sbrx_sbinit"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["sb_serial"] = UVM_PASSIVE;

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
