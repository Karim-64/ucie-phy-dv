`ifndef MBRX_EN_GEN_SUB_ENV_SVH
`define MBRX_EN_GEN_SUB_ENV_SVH

// Integration wrapper reusing Enable_Generator_MBRX_agent (ACTIVE, MBCLK),
// Enable_Generator_MBRX_scoreboard, and Enable_Generator_MBRX_subscriber
// wired through mbrx_en_gen_tlm_assembler (zero edits to ip_level/).
class mbrx_en_gen_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_en_gen_sub_env)

  Enable_Generator_MBRX_agent      agt;
  Enable_Generator_MBRX_scoreboard sb;
  Enable_Generator_MBRX_subscriber sub;
  mbrx_en_gen_tlm_assembler        asm;

  mbrx_top_env_cfg_obj             top_cfg;
  Enable_Generator_MBRX_agt_cfg_obj agt_cfg;

  function new(string name = "mbrx_en_gen_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = Enable_Generator_MBRX_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.Enable_Generator_MBRX_vif         = top_cfg.en_gen_vif;
    agt_cfg.is_active                         = top_cfg.en_gen_mode;
    agt_cfg.Enable_Generator_MBRX_has_monitor = 1'b1;
    uvm_config_db#(Enable_Generator_MBRX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = Enable_Generator_MBRX_agent::type_id::create("agt", this);
    asm = mbrx_en_gen_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = Enable_Generator_MBRX_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      sub = Enable_Generator_MBRX_subscriber::type_id::create("sub", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    mbrx_top_en_gen_sc_monitor sc_mon;
    super.connect_phase(phase);
    // Local agent -> local assembler -> reused leaf sb & sub
    agt.agt_aport.connect(asm.en_mon_imp);
    if (top_cfg.en_gen_mode == UVM_ACTIVE) begin
      agt.seqr.seqr_aport.connect(asm.en_seqr_imp);
      // Connect NBA write_eg_sc_mon path on same-cycle monitor override
      if ($cast(sc_mon, agt.mon))
        agt.seqr.seqr_aport.connect(sc_mon.sc_mon_aimp);
    end

    if (top_cfg.leaf_has_scoreboard)
      asm.asm_aport.connect(sb.sb_aimp);
    if (top_cfg.leaf_has_coverage)
      asm.asm_aport.connect(sub.analysis_export);
  endfunction
endclass

`endif // MBRX_EN_GEN_SUB_ENV_SVH
