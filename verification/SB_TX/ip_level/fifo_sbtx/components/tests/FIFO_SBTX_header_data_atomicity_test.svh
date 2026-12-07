`ifndef FIFO_SBTX_HEADER_DATA_ATOMICITY_TEST_SVH
`define FIFO_SBTX_HEADER_DATA_ATOMICITY_TEST_SVH

class FIFO_SBTX_header_data_atomicity_test extends uvm_test;
  `uvm_component_utils(FIFO_SBTX_header_data_atomicity_test)

  FIFO_SBTX_environment env;
  FIFO_SBTX_env_cfg_obj env_cfg;

  FIFO_SBTX_header_data_atomicity_sequence seq;

  function new(string name = "FIFO_SBTX_header_data_atomicity_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = FIFO_SBTX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual FIFO_SBTX_if#(FIFO_WIDTH, FIFO_DEPTH))::get(
            this, "", "FIFO_SBTX_VIF", env_cfg.FIFO_SBTX_vif))
      `uvm_fatal("FIFO_SBTX_TEST", "FIFO_SBTX_VIF not found in config_db")

    // Enable all components
    env_cfg.FIFO_SBTX_has_agent      = 1;
    env_cfg.FIFO_SBTX_has_scoreboard = 1;
    env_cfg.FIFO_SBTX_has_subscriber = 1;
    env_cfg.active_passive_agents["FIFO_SBTX"] = UVM_ACTIVE;

    uvm_config_db#(FIFO_SBTX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = FIFO_SBTX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    seq = FIFO_SBTX_header_data_atomicity_sequence::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agt.seqr);
    repeat(2) @(posedge env_cfg.FIFO_SBTX_vif.clk);
    phase.drop_objection(this);
  endtask
endclass

`endif // FIFO_SBTX_HEADER_DATA_ATOMICITY_TEST_SVH
