`ifndef TOGGLE_SYNCHRONIZER_BASE_TEST_SVH
`define TOGGLE_SYNCHRONIZER_BASE_TEST_SVH

class toggle_synchronizer_base_test extends uvm_test;
  `uvm_component_utils(toggle_synchronizer_base_test)

  toggle_synchronizer_environment env;
  toggle_synchronizer_env_cfg_obj env_cfg;
  toggle_synchronizer_virtual_sequence v_seq;

  function new(string name = "toggle_synchronizer_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env_cfg = toggle_synchronizer_env_cfg_obj::type_id::create("env_cfg");

    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if)::get(
            this, "", "TOGGLE_SYNCHRONIZER_SLOW_VIF", env_cfg.toggle_synchronizer_slow_vif))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_TEST", "TOGGLE_SYNCHRONIZER_SLOW_VIF not found in config_db")

    if (!uvm_config_db#(virtual toggle_synchronizer_fast_if)::get(
            this, "", "TOGGLE_SYNCHRONIZER_FAST_VIF", env_cfg.toggle_synchronizer_fast_vif))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_TEST", "TOGGLE_SYNCHRONIZER_FAST_VIF not found in config_db")

    env_cfg.toggle_synchronizer_has_scoreboard = 1;
    env_cfg.toggle_synchronizer_has_subscriber = 1;

    env_cfg.toggle_synchronizer_slow_has_agent = 1;
    env_cfg.slow_active_passive_agents = UVM_ACTIVE;

    env_cfg.toggle_synchronizer_fast_has_agent = 1;
    env_cfg.fast_active_passive_agents = UVM_ACTIVE;

    uvm_config_db#(toggle_synchronizer_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = toggle_synchronizer_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    v_seq = toggle_synchronizer_virtual_sequence::type_id::create("v_seq");
    v_seq.start(env.v_seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_BASE_TEST_SVH
