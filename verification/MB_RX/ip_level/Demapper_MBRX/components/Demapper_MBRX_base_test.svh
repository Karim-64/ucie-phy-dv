`ifndef DEMAPPER_MBRX_BASE_TEST_SVH
`define DEMAPPER_MBRX_BASE_TEST_SVH

class Demapper_MBRX_base_test extends uvm_test;
  `uvm_component_utils(Demapper_MBRX_base_test)

  Demapper_MBRX_environment env;
  Demapper_MBRX_env_cfg_obj env_cfg;
  Demapper_MBRX_vseq vseq;

  function new(string name = "Demapper_MBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Demapper_MBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Demapper_MBRX_mb_in_if#(W_D_SIZE, R_D_SIZE_Bytes))::get(this, "", "DEMAPPER_MBRX_MB_VIF", env_cfg.mb_vif))
      `uvm_fatal("DEMAPPER_MBRX_TEST", "DEMAPPER_MBRX_MB_VIF not found in config_db")

    if (!uvm_config_db#(virtual Demapper_MBRX_lclk_out_if#(W_D_SIZE, R_D_SIZE_Bytes))::get(this, "", "DEMAPPER_MBRX_LCLK_VIF", env_cfg.lclk_vif))
      `uvm_fatal("DEMAPPER_MBRX_TEST", "DEMAPPER_MBRX_LCLK_VIF not found in config_db")

    // Assign all env_cfg members for the env
    env_cfg.Demapper_MBRX_has_MB_agent = 1;
    env_cfg.Demapper_MBRX_has_LCLK_agent = 1;
    env_cfg.Demapper_MBRX_has_scoreboard = 1;
    env_cfg.Demapper_MBRX_has_coverage = 1;

    // Set agent active/passive modes
    env_cfg.active_passive_agents["MB"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["LCLK"] = UVM_ACTIVE;

    uvm_config_db#(Demapper_MBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);
    env = Demapper_MBRX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    vseq = Demapper_MBRX_vseq::type_id::create("vseq");

    phase.raise_objection(this);
    vseq.start(env.vseqr);
    #4ns; // let the monitors capture the DUT response to the last stimulus
    phase.drop_objection(this);
  endtask
endclass

`endif // DEMAPPER_MBRX_BASE_TEST_SVH
