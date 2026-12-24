`ifndef MBRX_TOP_ENVIRONMENT_SVH
`define MBRX_TOP_ENVIRONMENT_SVH

class mbrx_top_environment extends uvm_env;
  `uvm_component_utils(mbrx_top_environment)

  // ---- Top-Level Coordination, Assemblers, Scoreboard & Coverage ----
  mbrx_top_vseqr              vseqr;
  mbrx_top_in_tlm_assembler   top_in_asm;
  mbrx_top_out_tlm_assembler  top_out_asm;
  mbrx_top_scoreboard         top_sb;
  mbrx_top_coverage           top_cov;

  // ---- 6 Reused Leaf Sub-Environments ----
  mbrx_en_gen_sub_env         en_gen_env;
  mbrx_per_lane_sub_env       per_lane_env;
  mbrx_vchk_sub_env           vchk_env;
  mbrx_lfsr_sub_env           lfsr_env;
  mbrx_deser_sub_env          deser_env;
  mbrx_demapper_sub_env       demapper_env;

  // ---- 3 Top-Level Synchronizer Reactive Agents (LCLK, Agent-Only) ----
  mbrx_top_toggle_sync_reactive_agent  vfe_sync_agt;      // toggle_synchronizer_U0
  mbrx_top_toggle_sync_reactive_agent  detec_sync_agt;    // toggle_synchronizer_U1
  mbrx_top_data_sync_ra_reactive_agent data_sync_ra_agt;  // Data_Sync_RA_U0

  // ---- Extra Top-Level ACTIVE Agent (LCLK, Not Reactive) ----
  mbrx_top_err_thresh_agent            err_thresh_agt;

  // ---- Config Objects ----
  mbrx_top_env_cfg_obj                 cfg;
  toggle_synchronizer_slow_agt_cfg_obj vfe_sync_cfg;
  toggle_synchronizer_slow_agt_cfg_obj detec_sync_cfg;
  data_sync_ra_mbrx_agt_cfg_obj        data_sync_ra_cfg;
  mbrx_top_err_thresh_agt_cfg_obj      err_thresh_cfg;

  function new(string name = "mbrx_top_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    // Top-level components
    vseqr       = mbrx_top_vseqr::type_id::create("vseqr", this);
    top_in_asm  = mbrx_top_in_tlm_assembler::type_id::create("top_in_asm", this);
    top_out_asm = mbrx_top_out_tlm_assembler::type_id::create("top_out_asm", this);
    if (cfg.has_top_scoreboard)
      top_sb  = mbrx_top_scoreboard::type_id::create("top_sb", this);
    if (cfg.has_top_coverage)
      top_cov = mbrx_top_coverage::type_id::create("top_cov", this);

    // Apply Same-Cycle Reactive UVM pattern (NBA write + ->> nba_done + bottom @(drv_cb))
    // via factory overrides across all reused leaf drivers & monitors (zero edits to ip_level/)
    set_type_override_by_type(Enable_Generator_MBRX_driver::get_type(),         mbrx_top_en_gen_sc_driver::get_type());
    set_type_override_by_type(Enable_Generator_MBRX_monitor::get_type(),        mbrx_top_en_gen_sc_monitor::get_type());
    set_type_override_by_type(per_lane_mbrx_driver::get_type(),                 mbrx_top_per_lane_sc_driver::get_type());
    set_type_override_by_type(per_lane_mbrx_monitor::get_type(),                mbrx_top_per_lane_sc_monitor::get_type());
    set_type_override_by_type(valid_checker_mbrx_VC_monitor::get_type(),        mbrx_top_vchk_sc_monitor::get_type());
    set_type_override_by_type(All_Lanes_LFSR_MBRX_monitor::get_type(),          mbrx_top_lfsr_sc_monitor::get_type());
    set_type_override_by_type(all_lanes_deserializers_mbrx_monitor::get_type(), mbrx_top_deser_sc_monitor::get_type());
    set_type_override_by_type(Demapper_MBRX_LCLK_monitor::get_type(),           mbrx_top_demapper_lclk_sc_monitor::get_type());
    set_type_override_by_type(toggle_synchronizer_slow_monitor::get_type(),     mbrx_top_toggle_sync_slow_sc_monitor::get_type());
    set_type_override_by_type(data_sync_ra_mbrx_slow_monitor::get_type(),       mbrx_top_data_sync_ra_slow_sc_monitor::get_type());

    // Pass top_cfg to all 6 reused leaf sub-envs
    uvm_config_db#(mbrx_top_env_cfg_obj)::set(this, "*", "top_cfg", cfg);

    if (cfg.has_en_gen_env)   en_gen_env   = mbrx_en_gen_sub_env::type_id::create("en_gen_env", this);
    if (cfg.has_per_lane_env) per_lane_env = mbrx_per_lane_sub_env::type_id::create("per_lane_env", this);
    if (cfg.has_vchk_env)     vchk_env     = mbrx_vchk_sub_env::type_id::create("vchk_env", this);
    if (cfg.has_lfsr_env)     lfsr_env     = mbrx_lfsr_sub_env::type_id::create("lfsr_env", this);
    if (cfg.has_deser_env)    deser_env    = mbrx_deser_sub_env::type_id::create("deser_env", this);
    if (cfg.has_demapper_env) demapper_env = mbrx_demapper_sub_env::type_id::create("demapper_env", this);

    // 3 Top-Level Synchronizer Reactive Agents (LCLK)
    if (cfg.has_sync_agents) begin
      vfe_sync_cfg = toggle_synchronizer_slow_agt_cfg_obj::type_id::create("vfe_sync_cfg");
      vfe_sync_cfg.toggle_synchronizer_slow_vif = cfg.vfe_sync_vif;
      vfe_sync_cfg.is_active                    = UVM_PASSIVE;
      uvm_config_db#(toggle_synchronizer_slow_agt_cfg_obj)::set(this, "vfe_sync_agt", "cfg", vfe_sync_cfg);
      vfe_sync_agt = mbrx_top_toggle_sync_reactive_agent::type_id::create("vfe_sync_agt", this);

      detec_sync_cfg = toggle_synchronizer_slow_agt_cfg_obj::type_id::create("detec_sync_cfg");
      detec_sync_cfg.toggle_synchronizer_slow_vif = cfg.detec_sync_vif;
      detec_sync_cfg.is_active                    = UVM_PASSIVE;
      uvm_config_db#(toggle_synchronizer_slow_agt_cfg_obj)::set(this, "detec_sync_agt", "cfg", detec_sync_cfg);
      detec_sync_agt = mbrx_top_toggle_sync_reactive_agent::type_id::create("detec_sync_agt", this);

      data_sync_ra_cfg = data_sync_ra_mbrx_agt_cfg_obj::type_id::create("data_sync_ra_cfg");
      data_sync_ra_cfg.data_sync_ra_mbrx_vif         = cfg.data_sync_ra_vif;
      data_sync_ra_cfg.is_active                     = UVM_PASSIVE;
      data_sync_ra_cfg.data_sync_ra_mbrx_has_monitor = 1'b1;
      uvm_config_db#(data_sync_ra_mbrx_agt_cfg_obj)::set(this, "data_sync_ra_agt", "cfg", data_sync_ra_cfg);
      data_sync_ra_agt = mbrx_top_data_sync_ra_reactive_agent::type_id::create("data_sync_ra_agt", this);
    end

    // Extra Top-Level ACTIVE Agent (Error_Threshold + faulty_lanes, LCLK)
    if (cfg.has_err_thresh_agt) begin
      err_thresh_cfg = mbrx_top_err_thresh_agt_cfg_obj::type_id::create("err_thresh_cfg");
      err_thresh_cfg.err_thresh_vif = cfg.err_thresh_vif;
      err_thresh_cfg.is_active      = cfg.err_thresh_mode;
      err_thresh_cfg.has_monitor    = 1'b1;
      uvm_config_db#(mbrx_top_err_thresh_agt_cfg_obj)::set(this, "err_thresh_agt", "cfg", err_thresh_cfg);
      err_thresh_agt = mbrx_top_err_thresh_agent::type_id::create("err_thresh_agt", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // =========================================================================
    // 1. Virtual Sequencer Handles (3 Active + 4 Reactive)
    // =========================================================================
    if (cfg.has_en_gen_env && cfg.en_gen_mode == UVM_ACTIVE)
      vseqr.en_gen_seqr = en_gen_env.agt.seqr;
    if (cfg.has_per_lane_env && cfg.per_lane_mode == UVM_ACTIVE)
      vseqr.per_lane_seqr = per_lane_env.agt.seqr;
    if (cfg.has_err_thresh_agt && cfg.err_thresh_mode == UVM_ACTIVE)
      vseqr.err_thresh_seqr = err_thresh_agt.seqr;

    if (cfg.has_demapper_env)
      vseqr.demapper_seqr = demapper_env.agt.seqr;
    if (cfg.has_sync_agents) begin
      vseqr.vfe_sync_seqr     = vfe_sync_agt.seqr;
      vseqr.detec_sync_seqr   = detec_sync_agt.seqr;
      vseqr.data_sync_ra_seqr = data_sync_ra_agt.seqr;
    end

    // =========================================================================
    // 2. Top-Level Input & Output Assemblers -> Top Scoreboard & Top Coverage
    // =========================================================================
    if (cfg.has_en_gen_env && cfg.en_gen_mode == UVM_ACTIVE)
      en_gen_env.agt.seqr.seqr_aport.connect(top_in_asm.en_seqr_imp);
    if (cfg.has_per_lane_env && cfg.per_lane_mode == UVM_ACTIVE)
      per_lane_env.agt.seqr.seqr_aport.connect(top_in_asm.pl_seqr_imp);
    if (cfg.has_err_thresh_agt && cfg.err_thresh_mode == UVM_ACTIVE)
      err_thresh_agt.seqr_aport.connect(top_in_asm.et_seqr_imp);

    if (cfg.has_demapper_env)
      demapper_env.agt.agt_aport.connect(top_out_asm.dm_mon_imp);
    if (cfg.has_sync_agents) begin
      vfe_sync_agt.agt_aport.connect(top_out_asm.vfe_mon_imp);
      detec_sync_agt.agt_aport.connect(top_out_asm.det_mon_imp);
      data_sync_ra_agt.agt_aport.connect(top_out_asm.ra_mon_imp);
    end
    if (cfg.has_err_thresh_agt)
      err_thresh_agt.agt_aport.connect(top_out_asm.et_mon_imp);

    if (cfg.has_top_scoreboard) begin
      top_in_asm.top_in_aport.connect(top_sb.sb_top_in_aexport);
      top_out_asm.top_out_aport.connect(top_sb.sb_top_out_aexport);
    end
    if (cfg.has_top_coverage) begin
      top_in_asm.top_in_aport.connect(top_cov.top_in_imp);
      top_out_asm.top_out_aport.connect(top_cov.top_out_imp);
    end

    // =========================================================================
    // 3. Cross-Env TLM Fanout Into All 6 Leaf Assemblers
    // =========================================================================

    // From en_gen_seqr -> per_lane, vchk, lfsr, deser, demapper assemblers
    if (cfg.has_en_gen_env && cfg.en_gen_mode == UVM_ACTIVE) begin
      if (cfg.has_per_lane_env) en_gen_env.agt.seqr.seqr_aport.connect(per_lane_env.asm.en_seqr_imp);
      if (cfg.has_vchk_env)     en_gen_env.agt.seqr.seqr_aport.connect(vchk_env.asm.en_seqr_imp);
      if (cfg.has_lfsr_env)     en_gen_env.agt.seqr.seqr_aport.connect(lfsr_env.asm.en_seqr_imp);
      if (cfg.has_deser_env)    en_gen_env.agt.seqr.seqr_aport.connect(deser_env.asm.en_seqr_imp);
      if (cfg.has_demapper_env) en_gen_env.agt.seqr.seqr_aport.connect(demapper_env.asm.en_seqr_imp);
    end

    // From per_lane_seqr -> en_gen, vchk, lfsr, demapper assemblers
    if (cfg.has_per_lane_env && cfg.per_lane_mode == UVM_ACTIVE) begin
      if (cfg.has_en_gen_env)   per_lane_env.agt.seqr.seqr_aport.connect(en_gen_env.asm.pl_seqr_imp);
      if (cfg.has_vchk_env)     per_lane_env.agt.seqr.seqr_aport.connect(vchk_env.asm.pl_seqr_imp);
      if (cfg.has_lfsr_env)     per_lane_env.agt.seqr.seqr_aport.connect(lfsr_env.asm.pl_seqr_imp);
      if (cfg.has_demapper_env) per_lane_env.agt.seqr.seqr_aport.connect(demapper_env.asm.pl_seqr_imp);
    end

    // From en_gen_mon -> per_lane, vchk, lfsr, deser, demapper assemblers
    if (cfg.has_en_gen_env) begin
      if (cfg.has_per_lane_env) en_gen_env.agt.agt_aport.connect(per_lane_env.asm.en_mon_imp);
      if (cfg.has_vchk_env)     en_gen_env.agt.agt_aport.connect(vchk_env.asm.en_mon_imp);
      if (cfg.has_lfsr_env)     en_gen_env.agt.agt_aport.connect(lfsr_env.asm.en_mon_imp);
      if (cfg.has_deser_env)    en_gen_env.agt.agt_aport.connect(deser_env.asm.en_mon_imp);
      if (cfg.has_demapper_env) en_gen_env.agt.agt_aport.connect(demapper_env.asm.en_mon_imp);
    end

    // From vchk_mon (+Width_Degrade_reg & Error_Threshold_reg) -> en_gen, per_lane, demapper assemblers
    if (cfg.has_vchk_env) begin
      if (cfg.has_en_gen_env)   vchk_env.agt.agt_aport.connect(en_gen_env.asm.vc_mon_imp);
      if (cfg.has_per_lane_env) vchk_env.agt.agt_aport.connect(per_lane_env.asm.vc_mon_imp);
      if (cfg.has_demapper_env) vchk_env.agt.agt_aport.connect(demapper_env.asm.vc_mon_imp);
    end

    // From lfsr_mon -> per_lane, deser assemblers
    if (cfg.has_lfsr_env) begin
      if (cfg.has_per_lane_env) lfsr_env.agt.agt_aport.connect(per_lane_env.asm.lf_mon_imp);
      if (cfg.has_deser_env)    lfsr_env.agt.agt_aport.connect(deser_env.asm.lf_mon_imp);
    end

    // From per_lane_mon -> en_gen assembler (Comparison_Done feedback)
    if (cfg.has_per_lane_env && cfg.has_en_gen_env)
      per_lane_env.agt.agt_aport.connect(en_gen_env.asm.pl_mon_imp);

    // From deser_mon -> demapper assembler (All_Lanes[127:0])
    if (cfg.has_deser_env && cfg.has_demapper_env)
      deser_env.agt.agt_aport.connect(demapper_env.asm.ds_mon_imp);
  endfunction
endclass

`endif // MBRX_TOP_ENVIRONMENT_SVH
