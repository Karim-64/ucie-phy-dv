
`ifndef DATA_SYNC_RA_MBRX_BASE_TEST_SVH
`define DATA_SYNC_RA_MBRX_BASE_TEST_SVH

class data_sync_ra_mbrx_base_test extends uvm_test;
  `uvm_component_utils(data_sync_ra_mbrx_base_test)

  data_sync_ra_mbrx_environment env;
  data_sync_ra_mbrx_env_cfg_obj env_cfg;

  data_sync_reactive_vseq vseq;

  function new(string name = "data_sync_ra_mbrx_base_test",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object.
    env_cfg = data_sync_ra_mbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top).
    if (!uvm_config_db#(virtual data_sync_ra_mbrx_if#(WIDTH))::get(
          this, "", "DATA_SYNC_RA_MBRX_VIF",
          env_cfg.data_sync_ra_mbrx_vif))
      `uvm_fatal("DATA_SYNC_RA_MBRX_TEST",
                 "DATA_SYNC_RA_MBRX_VIF not found in config_db")

    // Enable environment components.
    env_cfg.data_sync_ra_mbrx_has_agent      = 1;
    env_cfg.data_sync_ra_mbrx_has_scoreboard = 1;
    env_cfg.data_sync_ra_mbrx_has_subscriber = 1;

    // Both agents are active because both have driving responsibilities.
    env_cfg.active_passive_agents["data_sync_ra_mbrx_fast"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["data_sync_ra_mbrx_slow"] = UVM_ACTIVE;

    // Pass configuration to the environment.
    uvm_config_db#(data_sync_ra_mbrx_env_cfg_obj)::set(
      this, "env", "cfg", env_cfg
    );

    // Create environment.
    env = data_sync_ra_mbrx_environment::type_id::create("env", this);

  endfunction


  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    // Create the virtual sequence.
    vseq = data_sync_reactive_vseq::type_id::create("vseq");

    // Start the virtual sequence on the parent sequencer.
    phase.raise_objection(this);

    vseq.start(env.parent_seqr);
    repeat(4)begin
      @(posedge env_cfg.data_sync_ra_mbrx_vif.slow_clk);
    end

    phase.drop_objection(this);

  endtask

endclass

`endif // DATA_SYNC_RA_MBRX_BASE_TEST_SVH
