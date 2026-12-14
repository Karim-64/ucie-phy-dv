`ifndef PERLANEID_GENERATOR_BASE_TEST_SVH
`define PERLANEID_GENERATOR_BASE_TEST_SVH

class PerLaneID_Generator_base_test extends uvm_test;
  `uvm_component_utils(PerLaneID_Generator_base_test)

  PerLaneID_Generator_environment env;
  PerLaneID_Generator_env_cfg_obj env_cfg;
  PerLaneID_EN_disabled_sequence PerLaneID_EN_disabled_seq;
  PerLaneID_EN_high_width_00_sequence PerLaneID_EN_high_width_00_seq;
  PerLaneID_EN_high_width_01_sequence PerLaneID_EN_high_width_01_seq;
  PerLaneID_EN_high_width_10_sequence PerLaneID_EN_high_width_10_seq;
  PerLaneID_EN_high_width_11_sequence PerLaneID_EN_high_width_11_seq;
  early_abort_mid_burst_sequence early_abort_mid_burst_seq;
  constrained_random_ltsm_training_sequence  constrained_random_ltsm_training_seq;
  repeated_enable_disable_stress_sequence repeated_enable_disable_stress_seq;
  width_change_during_training_sequence width_change_during_training_seq;

  function new(string name = "PerLaneID_Generator_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = PerLaneID_Generator_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual PerLaneID_Generator_if#())::get(
            this, "", "PERLANEID_GENERATOR_VIF", env_cfg.PerLaneID_Generator_vif))
      `uvm_fatal("PERLANEID_GENERATOR_TEST", "PERLANEID_GENERATOR_VIF not found in config_db")

    // Enable all components
    env_cfg.PerLaneID_Generator_has_agent      = 1;
    env_cfg.PerLaneID_Generator_has_scoreboard = 1;
    env_cfg.PerLaneID_Generator_has_subscriber = 1;
    env_cfg.active_passive_agents["PerLaneID_Generator"] = UVM_ACTIVE;

    uvm_config_db#(PerLaneID_Generator_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = PerLaneID_Generator_environment::type_id::create("env", this);

    PerLaneID_EN_disabled_seq = PerLaneID_EN_disabled_sequence::type_id::create("PerLaneID_EN_disabled_seq",this);
    PerLaneID_EN_high_width_00_seq    = PerLaneID_EN_high_width_00_sequence::type_id::create("PerLaneID_EN_high_width_00_seq",this);
    PerLaneID_EN_high_width_01_seq    = PerLaneID_EN_high_width_01_sequence::type_id::create("PerLaneID_EN_high_width_01_seq",this);
    PerLaneID_EN_high_width_10_seq    = PerLaneID_EN_high_width_10_sequence::type_id::create("PerLaneID_EN_high_width_10_seq",this);
    PerLaneID_EN_high_width_11_seq    = PerLaneID_EN_high_width_11_sequence::type_id::create("PerLaneID_EN_high_width_11_seq",this);
    early_abort_mid_burst_seq         = early_abort_mid_burst_sequence::type_id::create("early_abort_mid_burst_seq",this);
    constrained_random_ltsm_training_seq = constrained_random_ltsm_training_sequence::type_id::create("constrained_random_ltsm_training_seq",this);
    repeated_enable_disable_stress_seq = repeated_enable_disable_stress_sequence::type_id::create("repeated_enable_disable_stress_seq", this);
    width_change_during_training_seq = width_change_during_training_sequence::type_id::create("width_change_during_training_seq", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    int errors_before_width_change;
    super.run_phase(phase);
     phase.raise_objection(this);

    `uvm_info("run_phase", "PerLaneID_EN_disabled_seq sequence start", UVM_MEDIUM)
    PerLaneID_EN_disabled_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "PerLaneID_EN_disabled_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "PerLaneID_EN_high_width_00_seq sequence start", UVM_MEDIUM)
    PerLaneID_EN_high_width_00_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "PerLaneID_EN_high_width_00_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "PerLaneID_EN_high_width_01_seq sequence start", UVM_MEDIUM)
    PerLaneID_EN_high_width_01_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "PerLaneID_EN_high_width_01_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "PerLaneID_EN_high_width_10_seq sequence start", UVM_MEDIUM)
    PerLaneID_EN_high_width_10_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "PerLaneID_EN_high_width_10_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "PerLaneID_EN_high_width_11_seq sequence start", UVM_MEDIUM)
    PerLaneID_EN_high_width_11_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "PerLaneID_EN_high_width_11_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "early_abort_mid_burst_seq sequence start", UVM_MEDIUM)
    early_abort_mid_burst_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "early_abort_mid_burst_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "constrained_random_ltsm_training_seq sequence start", UVM_MEDIUM)
    constrained_random_ltsm_training_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "constrained_random_ltsm_training_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "repeated_enable_disable_stress_seq sequence start", UVM_MEDIUM)
    repeated_enable_disable_stress_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "repeated_enable_disable_stress_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "width_change_during_training_seq sequence start", UVM_MEDIUM)
    errors_before_width_change = env.sb.error_counter;
    width_change_during_training_seq.start(env.agt.seqr);
    if (env.sb.error_counter != errors_before_width_change)
      `uvm_error("WIDTH_CHANGE", "Per-Lane ID outputs did not match the registered width during training")
    `uvm_info("run_phase", "width_change_during_training_seq sequence completed", UVM_MEDIUM)

    repeat(1) @(posedge env_cfg.PerLaneID_Generator_vif.MB_CLK); // to sample last sequence item 

     phase.drop_objection(this);
  endtask
endclass

`endif // PERLANEID_GENERATOR_BASE_TEST_SVH
