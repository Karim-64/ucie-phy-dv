`ifndef ASYNC_FIFO_MBRX_BASE_TEST_SVH
`define ASYNC_FIFO_MBRX_BASE_TEST_SVH

class async_fifo_mbrx_base_test extends uvm_test;
  `uvm_component_utils(async_fifo_mbrx_base_test)

  async_fifo_mbrx_environment env;
  async_fifo_mbrx_env_cfg_obj env_cfg;
  async_fifo_mbrx_base_sequence seq;

  function new(string name = "async_fifo_mbrx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = async_fifo_mbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual async_fifo_mbrx_if#(W_D_SIZE, R_D_SIZE_Bytes))::get(
            this, "", "ASYNC_FIFO_MBRX_VIF", env_cfg.async_fifo_mbrx_vif))
      `uvm_fatal("ASYNC_FIFO_MBRX_TEST", "ASYNC_FIFO_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.async_fifo_mbrx_has_agent      = 1;
    env_cfg.async_fifo_mbrx_has_scoreboard = 1;
    env_cfg.async_fifo_mbrx_has_subscriber = 1;
    env_cfg.active_passive_agents["async_fifo_mbrx_write"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["async_fifo_mbrx_read"]  = UVM_ACTIVE;

    uvm_config_db#(async_fifo_mbrx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = async_fifo_mbrx_environment::type_id::create("env", this);
    seq = async_fifo_mbrx_base_sequence::type_id::create("seq");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq.start(env.vseqr);

    // Let the monitors and scoreboard drain the last few transactions.
    repeat (50) @(posedge env_cfg.async_fifo_mbrx_vif.i_r_clk);

    phase.drop_objection(this);
  endtask
endclass

`endif // ASYNC_FIFO_MBRX_BASE_TEST_SVH
