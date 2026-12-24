`ifndef ENABLE_GENERATOR_MBRX_BASE_TEST_SVH
`define ENABLE_GENERATOR_MBRX_BASE_TEST_SVH

class Enable_Generator_MBRX_base_test extends uvm_test;
  `uvm_component_utils(Enable_Generator_MBRX_base_test)

  Enable_Generator_MBRX_environment env;
  Enable_Generator_MBRX_env_cfg_obj env_cfg;

  function new(string name = "Enable_Generator_MBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Enable_Generator_MBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Enable_Generator_MBRX_if#(NUM_LANES, FRAME_LENGTH))::get(
            this, "", "ENABLE_GENERATOR_MBRX_VIF", env_cfg.Enable_Generator_MBRX_vif))
      `uvm_fatal("ENABLE_GENERATOR_MBRX_TEST", "ENABLE_GENERATOR_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.Enable_Generator_MBRX_has_agent      = 1;
    env_cfg.Enable_Generator_MBRX_has_scoreboard = 1;
    env_cfg.Enable_Generator_MBRX_has_subscriber = 1;
    env_cfg.active_passive_agents["Enable_Generator_MBRX"] = UVM_ACTIVE;

    uvm_config_db#(Enable_Generator_MBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = Enable_Generator_MBRX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Reusable helper for derived tests: raises objection, runs sequence, drops objection
  virtual task run_seq(uvm_phase phase, Enable_Generator_MBRX_base_sequence seq);
    phase.raise_objection(this);
    `uvm_info(get_type_name(), $sformatf("Starting %s", get_type_name()), UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask

  task run_phase(uvm_phase phase);
    Enable_Generator_MBRX_base_sequence seq;
    super.run_phase(phase);
    seq = Enable_Generator_MBRX_base_sequence::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // ENABLE_GENERATOR_MBRX_BASE_TEST_SVH
