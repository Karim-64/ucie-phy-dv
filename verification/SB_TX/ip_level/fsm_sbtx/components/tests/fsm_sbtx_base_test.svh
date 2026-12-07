`ifndef FSM_SBTX_BASE_TEST_SVH
`define FSM_SBTX_BASE_TEST_SVH

class fsm_sbtx_base_test extends uvm_test;
  `uvm_component_utils(fsm_sbtx_base_test)

  fsm_sbtx_environment env;
  fsm_sbtx_env_cfg_obj env_cfg;

  function new(string name = "fsm_sbtx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = fsm_sbtx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual fsm_sbtx_if#())::get(
            this, "", "FSM_SBTX_VIF", env_cfg.fsm_sbtx_vif))
      `uvm_fatal("FSM_SBTX_TEST", "FSM_SBTX_VIF not found in config_db")

    if (!uvm_config_db#(virtual fifo_bfm_if)::get(
            this, "", "FIFO_BFM_VIF", env_cfg.fifo_bfm_vif))
      `uvm_fatal("FSM_SBTX_TEST", "FIFO_BFM_VIF not found in config_db")

    // Enable all components
    env_cfg.fsm_sbtx_has_agent      = 1;
    env_cfg.fsm_sbtx_has_scoreboard = 1;
    env_cfg.fsm_sbtx_has_subscriber = 1;
    env_cfg.active_passive_agents["fsm_sbtx"] = UVM_ACTIVE;

    uvm_config_db#(fsm_sbtx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = fsm_sbtx_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    // TODO: Start sequences on the sequencer
    // e.g. fsm_sbtx_base_sequence seq = fsm_sbtx_base_sequence::type_id::create("seq");
    // phase.raise_objection(this);
    // seq.start(env.agt.seqr);
    // phase.drop_objection(this);
  endtask
endclass

`endif // FSM_SBTX_BASE_TEST_SVH
