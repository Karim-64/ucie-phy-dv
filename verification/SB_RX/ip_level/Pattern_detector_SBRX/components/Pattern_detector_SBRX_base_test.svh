`ifndef PATTERN_DETECTOR_SBRX_BASE_TEST_SVH
`define PATTERN_DETECTOR_SBRX_BASE_TEST_SVH

class Pattern_detector_SBRX_base_test extends uvm_test;
  `uvm_component_utils(Pattern_detector_SBRX_base_test)

  Pattern_detector_SBRX_environment              env;
  Pattern_detector_SBRX_env_cfg_obj              env_cfg;

  Pattern_detector_SBRX_cat1_reset_sequence      cat1_seq;
  Pattern_detector_SBRX_cat2_pattern_sequence    cat2_seq;
  Pattern_detector_SBRX_cat3_sbinit_sequence     cat3_seq;
  Pattern_detector_SBRX_cat4_valid_sequence      cat4_seq;
  Pattern_detector_SBRX_cat5_sequencing_sequence cat5_seq;
  Pattern_detector_SBRX_cat6_corner_sequence     cat6_seq;

  function new(string name = "Pattern_detector_SBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Pattern_detector_SBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Pattern_detector_SBRX_if#(DATA_WIDTH))::get(
            this, "", "PATTERN_DETECTOR_SBRX_VIF", env_cfg.Pattern_detector_SBRX_vif))
      `uvm_fatal("PATTERN_DETECTOR_SBRX_TEST", "PATTERN_DETECTOR_SBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.Pattern_detector_SBRX_has_agent      = 1;
    env_cfg.Pattern_detector_SBRX_has_scoreboard = 1;
    env_cfg.Pattern_detector_SBRX_has_subscriber = 1;
    env_cfg.active_passive_agents["Pattern_detector_SBRX"] = UVM_ACTIVE;

    uvm_config_db#(Pattern_detector_SBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = Pattern_detector_SBRX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Runs all category sequences sequentially.
  // Individual category tests extend this class and override run_sequences().
  virtual task run_sequences();
    cat1_seq = Pattern_detector_SBRX_cat1_reset_sequence::type_id::create("cat1_seq");
    cat2_seq = Pattern_detector_SBRX_cat2_pattern_sequence::type_id::create("cat2_seq");
    cat3_seq = Pattern_detector_SBRX_cat3_sbinit_sequence::type_id::create("cat3_seq");
    cat4_seq = Pattern_detector_SBRX_cat4_valid_sequence::type_id::create("cat4_seq");
    cat5_seq = Pattern_detector_SBRX_cat5_sequencing_sequence::type_id::create("cat5_seq");
    cat6_seq = Pattern_detector_SBRX_cat6_corner_sequence::type_id::create("cat6_seq");

    `uvm_info("BASE_TEST", "Starting CAT-01: Reset & Initialization Sequence", UVM_LOW)
    cat1_seq.start(env.agt.seqr);

    `uvm_info("BASE_TEST", "Starting CAT-02: Clock Pattern Detection Sequence", UVM_LOW)
    cat2_seq.start(env.agt.seqr);

    `uvm_info("BASE_TEST", "Starting CAT-03: SBINIT Out of Reset Detection Sequence", UVM_LOW)
    cat3_seq.start(env.agt.seqr);

    `uvm_info("BASE_TEST", "Starting CAT-04: Input Qualification (data_valid) Sequence", UVM_LOW)
    cat4_seq.start(env.agt.seqr);

    `uvm_info("BASE_TEST", "Starting CAT-05: Output Independence & Sequencing Sequence", UVM_LOW)
    cat5_seq.start(env.agt.seqr);

    `uvm_info("BASE_TEST", "Starting CAT-06: Corner Cases & Bit-Level Stress Sequence", UVM_LOW)
    cat6_seq.start(env.agt.seqr);
  endtask

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    run_sequences();
    phase.drop_objection(this);
  endtask
endclass

`endif // PATTERN_DETECTOR_SBRX_BASE_TEST_SVH
