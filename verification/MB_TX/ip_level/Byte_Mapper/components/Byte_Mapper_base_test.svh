`ifndef BYTE_MAPPER_BASE_TEST_SVH
`define BYTE_MAPPER_BASE_TEST_SVH

class Byte_Mapper_base_test extends uvm_test;
  `uvm_component_utils(Byte_Mapper_base_test)

  Byte_Mapper_environment env;
  Byte_Mapper_env_cfg_obj env_cfg;

  function new(string name = "Byte_Mapper_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Byte_Mapper_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Byte_Mapper_if#())::get(
            this, "", "BYTE_MAPPER_VIF", env_cfg.Byte_Mapper_vif))
      `uvm_fatal("BYTE_MAPPER_TEST", "BYTE_MAPPER_VIF not found in config_db")

    // Enable all components
    env_cfg.Byte_Mapper_has_agent      = 1;
    env_cfg.Byte_Mapper_has_scoreboard = 1;
    env_cfg.Byte_Mapper_has_subscriber = 1;
    env_cfg.active_passive_agents["Byte_Mapper"] = UVM_ACTIVE;

    uvm_config_db#(Byte_Mapper_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = Byte_Mapper_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    phase.raise_objection(this);

    // Derived tests override run_sequences() to start their own sequence(s).
    // The base test keeps the original behaviour: disabled-width sequence.
    run_sequences();

    repeat(1) @(posedge env_cfg.Byte_Mapper_vif.clk);
    phase.drop_objection(this);
  endtask

  // -------------------------------------------------------------------------
  //  Hook for derived tests: start the test-specific sequence(s) here.
  //  Base implementation preserves the original behaviour.
  // -------------------------------------------------------------------------
  virtual task run_sequences();
    return;
  endtask
endclass

`endif // BYTE_MAPPER_BASE_TEST_SVH
