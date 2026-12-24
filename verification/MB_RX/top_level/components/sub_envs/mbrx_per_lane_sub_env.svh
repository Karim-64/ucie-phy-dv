`ifndef MBRX_PER_LANE_SUB_ENV_SVH
`define MBRX_PER_LANE_SUB_ENV_SVH

// Integration wrapper reusing per_lane_mbrx_agent (ACTIVE, MBCLK),
// per_lane_mbrx_scoreboard, and per_lane_mbrx_subscriber wired through
// mbrx_per_lane_tlm_assembler.
class mbrx_per_lane_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_per_lane_sub_env)

  per_lane_mbrx_agent          agt;
  per_lane_mbrx_scoreboard     sb;
  per_lane_mbrx_subscriber     sub;
  mbrx_per_lane_tlm_assembler  asm;

  mbrx_top_env_cfg_obj         top_cfg;
  per_lane_mbrx_agt_cfg_obj    agt_cfg;

  function new(string name = "mbrx_per_lane_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = per_lane_mbrx_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.per_lane_mbrx_vif         = top_cfg.per_lane_vif;
    agt_cfg.is_active                 = top_cfg.per_lane_mode;
    agt_cfg.per_lane_mbrx_has_monitor = 1'b1;
    uvm_config_db#(per_lane_mbrx_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = per_lane_mbrx_agent::type_id::create("agt", this);
    asm = mbrx_per_lane_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = per_lane_mbrx_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      sub = per_lane_mbrx_subscriber::type_id::create("sub", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    mbrx_top_per_lane_sc_monitor sc_mon;
    super.connect_phase(phase);
    agt.agt_aport.connect(asm.pl_mon_imp);
    if (top_cfg.per_lane_mode == UVM_ACTIVE) begin
      agt.seqr.seqr_aport.connect(asm.pl_seqr_imp);
      // Connect NBA write_pl_sc_mon path on same-cycle monitor override
      if ($cast(sc_mon, agt.mon))
        agt.seqr.seqr_aport.connect(sc_mon.sc_mon_aimp);
    end

    if (top_cfg.leaf_has_scoreboard)
      asm.asm_aport.connect(sb.sb_aexport);
    if (top_cfg.leaf_has_coverage)
      asm.asm_aport.connect(sub.analysis_export);
  endfunction
endclass

`endif // MBRX_PER_LANE_SUB_ENV_SVH
