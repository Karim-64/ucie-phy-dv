`ifndef VALTRAIN_GENERATOR_BASE_TEST_SVH
`define VALTRAIN_GENERATOR_BASE_TEST_SVH

class VALTRAIN_Generator_base_test extends uvm_test;
  `uvm_component_utils(VALTRAIN_Generator_base_test)

  VALTRAIN_Generator_environment env;
  VALTRAIN_Generator_env_cfg_obj env_cfg;

  VALTRAIN_Generator_reset_sequence rst_seq;
  VALTRAIN_Generator_active_sequence active_seq;
  VALTRAIN_Generator_more_than_128_iterations_sequence mr_128_seq;
  VALTRAIN_Generator_interruption_sequence  interrupt_seq;

  function new(string name = "VALTRAIN_Generator_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = VALTRAIN_Generator_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual VALTRAIN_Generator_if#())::get(
            this, "", "VALTRAIN_GENERATOR_VIF", env_cfg.VALTRAIN_Generator_vif))
      `uvm_fatal("VALTRAIN_GENERATOR_TEST", "VALTRAIN_GENERATOR_VIF not found in config_db")

    // Enable all components
    env_cfg.VALTRAIN_Generator_has_agent      = 1;
    env_cfg.VALTRAIN_Generator_has_scoreboard = 1;
    env_cfg.VALTRAIN_Generator_has_subscriber = 1;
    env_cfg.active_passive_agents["VALTRAIN_Generator"] = UVM_ACTIVE;

    uvm_config_db#(VALTRAIN_Generator_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = VALTRAIN_Generator_environment::type_id::create("env", this);

    rst_seq       = VALTRAIN_Generator_reset_sequence::type_id::create("rst_seq", this);
    active_seq    = VALTRAIN_Generator_active_sequence::type_id::create("active_seq", this);
    mr_128_seq    = VALTRAIN_Generator_more_than_128_iterations_sequence::type_id::create("mr_128_seq", this);
    interrupt_seq = VALTRAIN_Generator_interruption_sequence::type_id::create("interrupt_seq", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    `uvm_info("run_phase", "rst_seq sequence start", UVM_MEDIUM)
    rst_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "rst_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "active_seq sequence start", UVM_MEDIUM)
    active_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "active_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "rst_seq sequence start", UVM_MEDIUM)
    rst_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "rst_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "mr_128_seq sequence start", UVM_MEDIUM)
    mr_128_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "mr_128_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "rst_seq sequence start", UVM_MEDIUM)
    rst_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "rst_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "interrupt_seq sequence start", UVM_MEDIUM)
    interrupt_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "interrupt_seq sequence completed", UVM_MEDIUM)

    phase.drop_objection(this);
  endtask
endclass

`endif // VALTRAIN_GENERATOR_BASE_TEST_SVH
