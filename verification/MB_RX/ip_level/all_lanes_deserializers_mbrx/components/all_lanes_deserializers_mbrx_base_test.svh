`ifndef ALL_LANES_DESERIALIZERS_MBRX_BASE_TEST_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_BASE_TEST_SVH

class all_lanes_deserializers_mbrx_base_test extends uvm_test;
  `uvm_component_utils(all_lanes_deserializers_mbrx_base_test)

  all_lanes_deserializers_mbrx_environment env;
  all_lanes_deserializers_mbrx_env_cfg_obj env_cfg;
  all_lanes_deserializers_mbrx_base_sequence seq;

  function new(string name = "all_lanes_deserializers_mbrx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = all_lanes_deserializers_mbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual all_lanes_deserializers_mbrx_if#(FRAME_LENGTH, NUM_LANES, W_D_SIZE))::get(
            this, "", "ALL_LANES_DESERIALIZERS_MBRX_VIF", env_cfg.all_lanes_deserializers_mbrx_vif))
      `uvm_fatal("ALL_LANES_DESERIALIZERS_MBRX_TEST", "ALL_LANES_DESERIALIZERS_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.all_lanes_deserializers_mbrx_has_agent      = 1;
    env_cfg.all_lanes_deserializers_mbrx_has_scoreboard = 1;
    env_cfg.all_lanes_deserializers_mbrx_has_subscriber = 1;
    env_cfg.active_passive_agents["all_lanes_deserializers_mbrx"] = UVM_ACTIVE;

    uvm_config_db#(all_lanes_deserializers_mbrx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = all_lanes_deserializers_mbrx_environment::type_id::create("env", this);
    seq= all_lanes_deserializers_mbrx_base_sequence::type_id::create("seq",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    // TODO: Start sequences on the sequencer
    phase.raise_objection(this);
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_BASE_TEST_SVH
