`ifndef ALL_LANES_LFSR_MBRX_BASE_TEST_SVH
`define ALL_LANES_LFSR_MBRX_BASE_TEST_SVH

class All_Lanes_LFSR_MBRX_base_test extends uvm_test;
  `uvm_component_utils(All_Lanes_LFSR_MBRX_base_test)

  All_Lanes_LFSR_MBRX_environment  env;
  All_Lanes_LFSR_MBRX_env_cfg_obj  env_cfg;
  time                             drain_time = 10ns;

  function new(string name = "All_Lanes_LFSR_MBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = All_Lanes_LFSR_MBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual All_Lanes_LFSR_MBRX_if#(LFSR_WIDTH, NUM_LANES))::get(
            this, "", "ALL_LANES_LFSR_MBRX_VIF", env_cfg.All_Lanes_LFSR_MBRX_vif))
      `uvm_fatal("ALL_LANES_LFSR_MBRX_TEST", "ALL_LANES_LFSR_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.All_Lanes_LFSR_MBRX_has_agent      = 1;
    env_cfg.All_Lanes_LFSR_MBRX_has_scoreboard = 1;
    env_cfg.All_Lanes_LFSR_MBRX_has_subscriber = 1;
    env_cfg.active_passive_agents["All_Lanes_LFSR_MBRX"] = UVM_ACTIVE;

    uvm_config_db#(All_Lanes_LFSR_MBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = All_Lanes_LFSR_MBRX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // -------------------------------------------------------------------------
  //  Configurable Test Hooks (overridden by derived TC tests)
  // -------------------------------------------------------------------------
  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return null;
  endfunction

  virtual function void configure_test_seq(All_Lanes_LFSR_MBRX_base_sequence seq);
    if (!seq.randomize())
      `uvm_fatal(get_type_name(), $sformatf("Failed to randomize sequence %s", seq.get_name()))
  endfunction

  task run_phase(uvm_phase phase);
    All_Lanes_LFSR_MBRX_base_sequence seq;
    super.run_phase(phase);

    seq = create_test_seq();
    if (seq == null) begin
      `uvm_warning(get_type_name(), "No test sequence created; base test exiting without stimulus.")
      return;
    end

    configure_test_seq(seq);

    phase.raise_objection(this);
    phase.phase_done.set_drain_time(this, drain_time);
    `uvm_info(get_type_name(), $sformatf("Starting sequence '%s'", seq.get_type_name()), UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // ALL_LANES_LFSR_MBRX_BASE_TEST_SVH
