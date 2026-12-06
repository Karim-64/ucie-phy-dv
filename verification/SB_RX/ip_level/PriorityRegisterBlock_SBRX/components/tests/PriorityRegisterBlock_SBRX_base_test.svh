`ifndef PRIORITYREGISTERBLOCK_SBRX_BASE_TEST_SVH
`define PRIORITYREGISTERBLOCK_SBRX_BASE_TEST_SVH

class PriorityRegisterBlock_SBRX_base_test extends uvm_test;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_base_test)

  PriorityRegisterBlock_SBRX_environment env;
  PriorityRegisterBlock_SBRX_env_cfg_obj env_cfg;

  function new(string name = "PriorityRegisterBlock_SBRX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = PriorityRegisterBlock_SBRX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual PriorityRegisterBlock_SBRX_if#(DATA_WIDTH, CHUNK_WIDTH))::get(
            this, "", "PRIORITYREGISTERBLOCK_SBRX_VIF", env_cfg.PriorityRegisterBlock_SBRX_vif))
      `uvm_fatal("PRIORITYREGISTERBLOCK_SBRX_TEST", "PRIORITYREGISTERBLOCK_SBRX_VIF not found in config_db")

    // Enable all components
    env_cfg.PriorityRegisterBlock_SBRX_has_agent      = 1;
    env_cfg.PriorityRegisterBlock_SBRX_has_scoreboard = 1;
    env_cfg.PriorityRegisterBlock_SBRX_has_subscriber = 1;
    env_cfg.active_passive_agents["PriorityRegisterBlock_SBRX"] = UVM_ACTIVE;

    uvm_config_db#(PriorityRegisterBlock_SBRX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = PriorityRegisterBlock_SBRX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  virtual task run_phase(uvm_phase phase);
    PriorityRegisterBlock_SBRX_reset_sequence          reset_seq;
    PriorityRegisterBlock_SBRX_src_avail_sequence      src_avail_seq;
    PriorityRegisterBlock_SBRX_arbitration_sequence    arbitration_seq;
    PriorityRegisterBlock_SBRX_credit_sequence         credit_seq;
    PriorityRegisterBlock_SBRX_clk_hs_sequence         clk_hs_seq;
    PriorityRegisterBlock_SBRX_data_integrity_sequence data_integrity_seq;
    PriorityRegisterBlock_SBRX_protocol_sequence       protocol_seq;
    PriorityRegisterBlock_SBRX_ordering_sequence       ordering_seq;
    PriorityRegisterBlock_SBRX_stress_sequence         stress_seq;
    PriorityRegisterBlock_SBRX_error_inj_sequence      error_inj_seq;

    super.run_phase(phase);

    reset_seq          = PriorityRegisterBlock_SBRX_reset_sequence::type_id::create("reset_seq");
    src_avail_seq      = PriorityRegisterBlock_SBRX_src_avail_sequence::type_id::create("src_avail_seq");
    arbitration_seq    = PriorityRegisterBlock_SBRX_arbitration_sequence::type_id::create("arbitration_seq");
    credit_seq         = PriorityRegisterBlock_SBRX_credit_sequence::type_id::create("credit_seq");
    clk_hs_seq         = PriorityRegisterBlock_SBRX_clk_hs_sequence::type_id::create("clk_hs_seq");
    data_integrity_seq = PriorityRegisterBlock_SBRX_data_integrity_sequence::type_id::create("data_integrity_seq");
    protocol_seq       = PriorityRegisterBlock_SBRX_protocol_sequence::type_id::create("protocol_seq");
    ordering_seq       = PriorityRegisterBlock_SBRX_ordering_sequence::type_id::create("ordering_seq");
    stress_seq         = PriorityRegisterBlock_SBRX_stress_sequence::type_id::create("stress_seq");
    error_inj_seq      = PriorityRegisterBlock_SBRX_error_inj_sequence::type_id::create("error_inj_seq");

    // Run all category sequences back-to-back when base_test is selected directly
    phase.raise_objection(this);
    reset_seq.start(env.agt.seqr);
    src_avail_seq.start(env.agt.seqr);
    arbitration_seq.start(env.agt.seqr);
    credit_seq.start(env.agt.seqr);
    clk_hs_seq.start(env.agt.seqr);
    data_integrity_seq.start(env.agt.seqr);
    protocol_seq.start(env.agt.seqr);
    ordering_seq.start(env.agt.seqr);
    stress_seq.start(env.agt.seqr);
    error_inj_seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_BASE_TEST_SVH
