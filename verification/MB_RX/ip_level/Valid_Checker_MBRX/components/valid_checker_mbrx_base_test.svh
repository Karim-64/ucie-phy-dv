`ifndef VALID_CHECKER_MBRX_BASE_TEST_SVH
`define VALID_CHECKER_MBRX_BASE_TEST_SVH

class valid_checker_mbrx_base_test extends uvm_test;
  `uvm_component_utils(valid_checker_mbrx_base_test)

  valid_checker_mbrx_environment env;
  valid_checker_mbrx_env_cfg_obj env_cfg;
  valid_checker_mbrx_vseq vseq;

  function new(string name = "valid_checker_mbrx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = valid_checker_mbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual valid_checker_mbrx_vc_if#(FRAME_LENGTH))::get(this, "", "VALID_CHECKER_MBRX_VC_VIF", env_cfg.vc_vif))
      `uvm_fatal("VALID_CHECKER_MBRX_TEST", "VALID_CHECKER_MBRX_VC_VIF not found in config_db")

    // Assign all env_cfg members for the env
    env_cfg.valid_checker_mbrx_has_VC_agent = 1;
    env_cfg.valid_checker_mbrx_has_scoreboard = 1;
    env_cfg.valid_checker_mbrx_has_coverage = 1;

    // Set agent active/passive modes
    env_cfg.active_passive_agents["VC"] = UVM_ACTIVE;

    uvm_config_db#(valid_checker_mbrx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);
    env = valid_checker_mbrx_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    vseq = valid_checker_mbrx_vseq::type_id::create("vseq");

    phase.raise_objection(this);
    vseq.start(env.vseqr);
    #4ns; // let the monitors capture the DUT response to the last stimulus
    phase.drop_objection(this);
  endtask
endclass

`endif // VALID_CHECKER_MBRX_BASE_TEST_SVH
