`ifndef PER_LANE_MBRX_BASE_TEST_SVH
`define PER_LANE_MBRX_BASE_TEST_SVH

class per_lane_mbrx_base_test extends uvm_test;
  `uvm_component_utils(per_lane_mbrx_base_test)

  per_lane_mbrx_environment env;
  per_lane_mbrx_env_cfg_obj env_cfg;

  per_lane_mbrx_rst_sequence             rst_seq;
  per_lane_mbrx_lfsr_sequence            lfsr_seq;
  per_lane_mbrx_lane_id_sequence         lane_id_seq;
  per_lane_mbrx_threshold_sweep_sequence threshold_sweep_seq;
  per_lane_mbrx_corner_cases_sequence    corner_cases_seq;
  per_lane_mbrx_b2b_sequence             b2b_seq;

  function new(string name = "per_lane_mbrx_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = per_lane_mbrx_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual per_lane_mbrx_if#(NUM_LANES))::get(
            this, "", "PER_LANE_MBRX_VIF", env_cfg.per_lane_mbrx_vif))
      `uvm_fatal("PER_LANE_MBRX_TEST", "PER_LANE_MBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.per_lane_mbrx_has_agent      = 1;
    env_cfg.per_lane_mbrx_has_scoreboard = 1;
    env_cfg.per_lane_mbrx_has_subscriber = 1;
    env_cfg.active_passive_agents["per_lane_mbrx"] = UVM_ACTIVE;

    uvm_config_db#(per_lane_mbrx_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env                 = per_lane_mbrx_environment::type_id::create("env", this);
    rst_seq             = per_lane_mbrx_rst_sequence::type_id::create("rst_seq");
    lfsr_seq            = per_lane_mbrx_lfsr_sequence::type_id::create("lfsr_seq");
    lane_id_seq         = per_lane_mbrx_lane_id_sequence::type_id::create("lane_id_seq");
    threshold_sweep_seq = per_lane_mbrx_threshold_sweep_sequence::type_id::create("threshold_sweep_seq");
    corner_cases_seq    = per_lane_mbrx_corner_cases_sequence::type_id::create("corner_cases_seq");
    b2b_seq             = per_lane_mbrx_b2b_sequence::type_id::create("b2b_seq");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    rst_seq.start(env.agt.seqr);
    lfsr_seq.start(env.agt.seqr);
    lane_id_seq.start(env.agt.seqr);
    threshold_sweep_seq.start(env.agt.seqr);
    corner_cases_seq.start(env.agt.seqr);
    b2b_seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // PER_LANE_MBRX_BASE_TEST_SVH
