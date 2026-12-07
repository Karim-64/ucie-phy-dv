`ifndef ASYNC_FIFO_SBRX_BASE_TEST_SVH
`define ASYNC_FIFO_SBRX_BASE_TEST_SVH

class async_fifo_sbrx_base_test extends uvm_test;
  `uvm_component_utils(async_fifo_sbrx_base_test)

  async_fifo_sbrx_environment env;
  async_fifo_sbrx_env_cfg_obj env_cfg;

  function new(string name = "async_fifo_sbrx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = async_fifo_sbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual async_fifo_sbrx_if#(DATA_WIDTH))::get(
            this, "", "ASYNC_FIFO_SBRX_VIF", env_cfg.async_fifo_sbrx_vif))
      `uvm_fatal("ASYNC_FIFO_SBRX_TEST", "ASYNC_FIFO_SBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.async_fifo_sbrx_has_agent      = 1;
    env_cfg.async_fifo_sbrx_has_scoreboard = 1;
    env_cfg.async_fifo_sbrx_has_subscriber = 1;
    env_cfg.active_passive_agents["async_fifo_sbrx_write"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["async_fifo_sbrx_read"]  = UVM_ACTIVE;

    uvm_config_db#(async_fifo_sbrx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = async_fifo_sbrx_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Helper to run a virtual sequence with objection handling
  protected task run_seq(uvm_phase phase, uvm_sequence seq);
    phase.raise_objection(this);
    seq.start(env.vseqr);
    phase.drop_objection(this);
  endtask

endclass

`endif // ASYNC_FIFO_SBRX_BASE_TEST_SVH
