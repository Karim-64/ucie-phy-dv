`ifndef TIMER_MBRX_BASE_TEST_SVH
`define TIMER_MBRX_BASE_TEST_SVH

class Timer_MBRX_base_test extends uvm_test;
  `uvm_component_utils(Timer_MBRX_base_test)

  Timer_MBRX_environment env;
  Timer_MBRX_env_cfg_obj env_cfg;
  Timer_MBRX_base_sequence seq;

  function new(string name = "Timer_MBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Timer_MBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Timer_MBRX_if#(NO_OF_CYCLES))::get(
            this, "", "TIMER_MBRX_VIF", env_cfg.Timer_MBRX_vif))
      `uvm_fatal("TIMER_MBRX_TEST", "TIMER_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.Timer_MBRX_has_agent      = 1;
    env_cfg.Timer_MBRX_has_scoreboard = 1;
    env_cfg.Timer_MBRX_has_subscriber = 1;
    env_cfg.active_passive_agents["Timer_MBRX"] = UVM_ACTIVE;

    uvm_config_db#(Timer_MBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = Timer_MBRX_environment::type_id::create("env", this);
    seq = Timer_MBRX_base_sequence::type_id::create("seq");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // TIMER_MBRX_BASE_TEST_SVH
