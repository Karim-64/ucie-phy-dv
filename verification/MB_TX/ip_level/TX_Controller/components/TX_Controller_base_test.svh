`ifndef TX_CONTROLLER_BASE_TEST_SVH
`define TX_CONTROLLER_BASE_TEST_SVH

class TX_Controller_base_test extends uvm_test;
  `uvm_component_utils(TX_Controller_base_test)

  TX_Controller_environment env;
  TX_Controller_env_cfg_obj env_cfg;
  txc_powerup_rst_sequence txc_powerup_rst_seq;
  txc_valtrain_idle_interruption_sequence txc_valtrain_idle_interruption_seq;
  txc_perlaneid_idle_interruption_sequence txc_perlaneid_idle_interruption_seq;
  txc_lfsr_idle_interruption_sequence txc_lfsr_idle_interruption_seq;
  txc_all_idle_opcodes_seq txc_all_idle_opcodes_seq_h;
  txc_reserved_unmapped_opcodes_seq txc_reserved_unmapped_opcodes_seq_h;
  txc_valtrain_start_gating_seq txc_valtrain_start_gating_seq_h;
  txc_perlaneid_start_gating_seq txc_perlaneid_start_gating_seq_h;
  txc_lfsr_start_gating_seq txc_lfsr_start_gating_seq_h;
  txc_active_start_gating_seq txc_active_start_gating_seq_h;
  txc_opcode_decode_matrix_sequence txc_opcode_decode_matrix_seq;
  txc_width00_data_gating_seq txc_width00_data_gating_seq_h;
  txc_valtrain_opcodes_exit_seq txc_valtrain_opcodes_exit_seq_h;
  txc_perlaneid_init_repair_seq txc_perlaneid_init_repair_seq_h;
  txc_lfsr_all_opcodes_widths_seq txc_lfsr_all_opcodes_widths_seq_h;
  txc_valtrain_retrigger_after_completion_seq txc_valtrain_retrigger_seq;
  txc_lfsr_retrigger_after_completion_seq txc_lfsr_retrigger_seq;
  txc_perlaneid_retrigger_after_completion_seq txc_perlaneid_retrigger_seq;
  txc_active_single_chunk_seq txc_active_single_chunk_seq_h;
  txc_active_dual_fifo_priority_seq txc_active_dual_fifo_priority_seq_h;

  function new(string name = "TX_Controller_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = TX_Controller_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interface from config_db (set in tb_top)
    if (!uvm_config_db#(virtual TX_Controller_if#())::get(
            this, "", "TX_CONTROLLER_VIF", env_cfg.TX_Controller_vif))
      `uvm_fatal("TX_CONTROLLER_TEST", "TX_CONTROLLER_VIF not found in config_db")
    if (!uvm_config_db#(virtual VALTRAIN_Generator_bfm_if)::get(
            this, "", "VALTRAIN_GENERATOR_BFM_VIF", env_cfg.VALTRAIN_Generator_bfm_vif))
      `uvm_fatal("TX_CONTROLLER_TEST", "VALTRAIN_GENERATOR_BFM_VIF not found in config_db")
    if (!uvm_config_db#(virtual Byte_Mapper_bfm_if)::get(
            this, "", "BYTE_MAPPER_BFM_VIF", env_cfg.Byte_Mapper_bfm_vif))
      `uvm_fatal("TX_CONTROLLER_TEST", "BYTE_MAPPER_BFM_VIF not found in config_db")
    if (!uvm_config_db#(virtual PerLaneID_Generator_bfm_if)::get(
            this, "", "PERLANEID_GENERATOR_BFM_VIF", env_cfg.PerLaneID_Generator_bfm_vif))
      `uvm_fatal("TX_CONTROLLER_TEST", "PERLANEID_GENERATOR_BFM_VIF not found in config_db")

    // Enable all components
    env_cfg.TX_Controller_has_agent      = 1;
    env_cfg.TX_Controller_has_scoreboard = 1;
    env_cfg.TX_Controller_has_subscriber = 1;
    env_cfg.active_passive_agents["TX_Controller"] = UVM_ACTIVE;

    uvm_config_db#(TX_Controller_env_cfg_obj)::set(this, "env", "cfg", env_cfg);

    env = TX_Controller_environment::type_id::create("env", this);


    txc_powerup_rst_seq = txc_powerup_rst_sequence::type_id::create("txc_powerup_rst_seq", this);
    txc_valtrain_idle_interruption_seq = txc_valtrain_idle_interruption_sequence::type_id::create("txc_valtrain_idle_interruption_seq", this);
    txc_perlaneid_idle_interruption_seq = txc_perlaneid_idle_interruption_sequence::type_id::create("txc_perlaneid_idle_interruption_seq", this);
    txc_lfsr_idle_interruption_seq = txc_lfsr_idle_interruption_sequence::type_id::create("txc_lfsr_idle_interruption_seq", this);
    txc_all_idle_opcodes_seq_h = txc_all_idle_opcodes_seq::type_id::create("txc_all_idle_opcodes_seq", this);
    txc_reserved_unmapped_opcodes_seq_h = txc_reserved_unmapped_opcodes_seq::type_id::create("txc_reserved_unmapped_opcodes_seq", this);
    txc_valtrain_start_gating_seq_h = txc_valtrain_start_gating_seq::type_id::create("txc_valtrain_start_gating_seq", this);
    txc_perlaneid_start_gating_seq_h = txc_perlaneid_start_gating_seq::type_id::create("txc_perlaneid_start_gating_seq", this);
    txc_lfsr_start_gating_seq_h = txc_lfsr_start_gating_seq::type_id::create("txc_lfsr_start_gating_seq", this);
    txc_active_start_gating_seq_h = txc_active_start_gating_seq::type_id::create("txc_active_start_gating_seq", this);
    txc_opcode_decode_matrix_seq = txc_opcode_decode_matrix_sequence::type_id::create("txc_opcode_decode_matrix_seq", this);
    txc_width00_data_gating_seq_h = txc_width00_data_gating_seq::type_id::create("txc_width00_data_gating_seq", this);
    txc_valtrain_opcodes_exit_seq_h = txc_valtrain_opcodes_exit_seq::type_id::create("txc_valtrain_opcodes_exit_seq", this);
    txc_perlaneid_init_repair_seq_h = txc_perlaneid_init_repair_seq::type_id::create("txc_perlaneid_init_repair_seq", this);
    txc_lfsr_all_opcodes_widths_seq_h = txc_lfsr_all_opcodes_widths_seq::type_id::create("txc_lfsr_all_opcodes_widths_seq", this);
    txc_valtrain_retrigger_seq = txc_valtrain_retrigger_after_completion_seq::type_id::create("txc_valtrain_retrigger_seq", this);
    txc_lfsr_retrigger_seq = txc_lfsr_retrigger_after_completion_seq::type_id::create("txc_lfsr_retrigger_seq", this);
    txc_perlaneid_retrigger_seq = txc_perlaneid_retrigger_after_completion_seq::type_id::create("txc_perlaneid_retrigger_seq", this);
    txc_active_single_chunk_seq_h = txc_active_single_chunk_seq::type_id::create("txc_active_single_chunk_seq", this);
    txc_active_dual_fifo_priority_seq_h = txc_active_dual_fifo_priority_seq::type_id::create("txc_active_dual_fifo_priority_seq", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    `uvm_info("run_phase", "txc_powerup_rst_seq sequence start", UVM_MEDIUM)
    txc_powerup_rst_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_powerup_rst_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_valtrain_idle_interruption_seq sequence start", UVM_MEDIUM)
    txc_valtrain_idle_interruption_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_valtrain_idle_interruption_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_perlaneid_idle_interruption_seq sequence start", UVM_MEDIUM)
    txc_perlaneid_idle_interruption_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_perlaneid_idle_interruption_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_lfsr_idle_interruption_seq sequence start", UVM_MEDIUM)
    txc_lfsr_idle_interruption_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_lfsr_idle_interruption_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_all_idle_opcodes_seq sequence start", UVM_MEDIUM)
    txc_all_idle_opcodes_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_all_idle_opcodes_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_reserved_unmapped_opcodes_seq sequence start", UVM_MEDIUM)
    txc_reserved_unmapped_opcodes_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_reserved_unmapped_opcodes_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_valtrain_start_gating_seq sequence start", UVM_MEDIUM)
    txc_valtrain_start_gating_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_valtrain_start_gating_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_perlaneid_start_gating_seq sequence start", UVM_MEDIUM)
    txc_perlaneid_start_gating_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_perlaneid_start_gating_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_lfsr_start_gating_seq sequence start", UVM_MEDIUM)
    txc_lfsr_start_gating_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_lfsr_start_gating_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_active_start_gating_seq sequence start", UVM_MEDIUM)
    txc_active_start_gating_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_active_start_gating_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_opcode_decode_matrix_seq sequence start", UVM_MEDIUM)
    txc_opcode_decode_matrix_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_opcode_decode_matrix_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_width00_data_gating_seq sequence start", UVM_MEDIUM)
    txc_width00_data_gating_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_width00_data_gating_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_valtrain_opcodes_exit_seq sequence start", UVM_MEDIUM)
    txc_valtrain_opcodes_exit_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_valtrain_opcodes_exit_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_perlaneid_init_repair_seq sequence start", UVM_MEDIUM)
    txc_perlaneid_init_repair_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_perlaneid_init_repair_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_lfsr_all_opcodes_widths_seq sequence start", UVM_MEDIUM)
    txc_lfsr_all_opcodes_widths_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_lfsr_all_opcodes_widths_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_valtrain_retrigger_seq sequence start", UVM_MEDIUM)
    txc_valtrain_retrigger_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_valtrain_retrigger_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_lfsr_retrigger_seq sequence start", UVM_MEDIUM)
    txc_lfsr_retrigger_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_lfsr_retrigger_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_perlaneid_retrigger_seq sequence start", UVM_MEDIUM)
    txc_perlaneid_retrigger_seq.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_perlaneid_retrigger_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_active_single_chunk_seq sequence start", UVM_MEDIUM)
    txc_active_single_chunk_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_active_single_chunk_seq sequence completed", UVM_MEDIUM)

    `uvm_info("run_phase", "txc_active_dual_fifo_priority_seq sequence start", UVM_MEDIUM)
    txc_active_dual_fifo_priority_seq_h.start(env.agt.seqr);
    `uvm_info("run_phase", "txc_active_dual_fifo_priority_seq sequence completed", UVM_MEDIUM)

    repeat (1) @(posedge env_cfg.TX_Controller_vif.MB_CLK);
    phase.drop_objection(this);
  endtask
endclass

`endif // TX_CONTROLLER_BASE_TEST_SVH
