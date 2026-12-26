`ifndef MBRX_TOP_BASE_TEST_SVH
`define MBRX_TOP_BASE_TEST_SVH

class mbrx_top_base_test extends uvm_test;
  `uvm_component_utils(mbrx_top_base_test)

  mbrx_top_environment env;
  mbrx_top_env_cfg_obj env_cfg;
  mbrx_top_vseq_cfg    vseq_cfg;
  mbrx_top_vseq        vseq;

  function new(string name = "mbrx_top_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Child tests override this hook to turn scenario knobs with zero new sequences
  virtual function void configure_vseq(mbrx_top_vseq_cfg cfg);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env_cfg  = mbrx_top_env_cfg_obj::type_id::create("env_cfg");
    vseq_cfg = mbrx_top_vseq_cfg::type_id::create("vseq_cfg");
    configure_vseq(vseq_cfg);

    if (!uvm_config_db#(virtual Enable_Generator_MBRX_if#(16, 8))::get(this, "", "EN_GEN_VIF", env_cfg.en_gen_vif))
      `uvm_fatal(get_type_name(), "EN_GEN_VIF not found in config_db")
    if (!uvm_config_db#(virtual per_lane_mbrx_if#(16))::get(this, "", "PER_LANE_VIF", env_cfg.per_lane_vif))
      `uvm_fatal(get_type_name(), "PER_LANE_VIF not found in config_db")
    if (!uvm_config_db#(virtual valid_checker_mbrx_vc_if#(8))::get(this, "", "VCHK_VIF", env_cfg.vchk_vif))
      `uvm_fatal(get_type_name(), "VCHK_VIF not found in config_db")
    if (!uvm_config_db#(virtual All_Lanes_LFSR_MBRX_if#(23, 16))::get(this, "", "LFSR_VIF", env_cfg.lfsr_vif))
      `uvm_fatal(get_type_name(), "LFSR_VIF not found in config_db")
    if (!uvm_config_db#(virtual all_lanes_deserializers_mbrx_if#(8, 16, 128))::get(this, "", "DESER_VIF", env_cfg.deser_vif))
      `uvm_fatal(get_type_name(), "DESER_VIF not found in config_db")
    if (!uvm_config_db#(virtual Demapper_MBRX_lclk_out_if#(128, 64))::get(this, "", "DEMAPPER_LCLK_VIF", env_cfg.demapper_lclk_vif))
      `uvm_fatal(get_type_name(), "DEMAPPER_LCLK_VIF not found in config_db")
    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if#())::get(this, "", "VFE_SYNC_VIF", env_cfg.vfe_sync_vif))
      `uvm_fatal(get_type_name(), "VFE_SYNC_VIF not found in config_db")
    if (!uvm_config_db#(virtual toggle_synchronizer_slow_if#())::get(this, "", "DETEC_SYNC_VIF", env_cfg.detec_sync_vif))
      `uvm_fatal(get_type_name(), "DETEC_SYNC_VIF not found in config_db")
    if (!uvm_config_db#(virtual data_sync_ra_mbrx_if#(16))::get(this, "", "DATA_SYNC_RA_VIF", env_cfg.data_sync_ra_vif))
      `uvm_fatal(get_type_name(), "DATA_SYNC_RA_VIF not found in config_db")
    if (!uvm_config_db#(virtual mbrx_top_err_thresh_faulty_if#(16, 16))::get(this, "", "ERR_THRESH_VIF", env_cfg.err_thresh_vif))
      `uvm_fatal(get_type_name(), "ERR_THRESH_VIF not found in config_db")

    uvm_config_db#(mbrx_top_env_cfg_obj)::set(this, "env", "cfg", env_cfg);
    uvm_config_db#(mbrx_top_vseq_cfg)::set(this, "env*", "vseq_cfg", vseq_cfg);
    env = mbrx_top_environment::type_id::create("env", this);
  endfunction

  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    vseq = mbrx_top_vseq::type_id::create("vseq");
    vseq.start(env.vseqr);
    if (env.top_sb != null) begin
      env.top_sb.wait_for_drain(vseq_cfg.drain_timeout);
    end
    phase.drop_objection(this);
  endtask
endclass

`endif // MBRX_TOP_BASE_TEST_SVH
