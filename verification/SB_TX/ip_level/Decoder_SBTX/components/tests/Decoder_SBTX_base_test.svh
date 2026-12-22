`ifndef DECODER_SBTX_BASE_TEST_SVH
`define DECODER_SBTX_BASE_TEST_SVH

class Decoder_SBTX_base_test extends uvm_test;
  `uvm_component_utils(Decoder_SBTX_base_test)

  Decoder_SBTX_environment env;
  Decoder_SBTX_env_cfg_obj env_cfg;
  Decoder_SBTX_vseq vseq;

  function new(string name = "Decoder_SBTX_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create and configure the environment config object
    env_cfg = Decoder_SBTX_env_cfg_obj::type_id::create("env_cfg");

    // Retrieve the virtual interfaces from config_db (set in tb_top)
    if (!uvm_config_db#(virtual Decoder_SBTX_control_if#(NC))::get(this, "", "DECODER_SBTX_CONTROL_VIF", env_cfg.control_vif))
      `uvm_fatal("DECODER_SBTX_TEST", "DECODER_SBTX_CONTROL_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_fifo_if#(NC))::get(this, "", "DECODER_SBTX_FIFO_VIF", env_cfg.fifo_vif))
      `uvm_fatal("DECODER_SBTX_TEST", "DECODER_SBTX_FIFO_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_uirb_if#(NC))::get(this, "", "DECODER_SBTX_UIRB_VIF", env_cfg.uirb_vif))
      `uvm_fatal("DECODER_SBTX_TEST", "DECODER_SBTX_UIRB_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_pe_if#(NC))::get(this, "", "DECODER_SBTX_PE_VIF", env_cfg.pe_vif))
      `uvm_fatal("DECODER_SBTX_TEST", "DECODER_SBTX_PE_VIF not found in config_db")

    if (!uvm_config_db#(virtual Decoder_SBTX_demux_if#(NC))::get(this, "", "DECODER_SBTX_DEMUX_VIF", env_cfg.demux_vif))
      `uvm_fatal("DECODER_SBTX_TEST", "DECODER_SBTX_DEMUX_VIF not found in config_db")

    // Assign all env_cfg members for the env
    env_cfg.Decoder_SBTX_has_control_agent = 1;
    env_cfg.Decoder_SBTX_has_fifo_agent = 1;
    env_cfg.Decoder_SBTX_has_uirb_agent = 1;
    env_cfg.Decoder_SBTX_has_pe_agent = 1;
    env_cfg.Decoder_SBTX_has_demux_agent = 1;
    env_cfg.Decoder_SBTX_has_scoreboard = 1;
    env_cfg.Decoder_SBTX_has_coverage = 1;

    // Set agent active/passive modes
    env_cfg.active_passive_agents["control"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["fifo"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["uirb"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["pe"] = UVM_ACTIVE;
    env_cfg.active_passive_agents["demux"] = UVM_PASSIVE;

    uvm_config_db#(Decoder_SBTX_env_cfg_obj)::set(this, "env", "cfg", env_cfg);
    env = Decoder_SBTX_environment::type_id::create("env", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    vseq = Decoder_SBTX_vseq::type_id::create("vseq");

    phase.raise_objection(this);
    phase.phase_done.set_drain_time(this, 4ns);
    vseq.start(env.vseqr);
    // #4ns; // let the monitors capture the DUT response to the last stimulus
    phase.drop_objection(this);
  endtask
endclass

`endif // DECODER_SBTX_BASE_TEST_SVH
