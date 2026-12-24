`ifndef MBRX_VCHK_SUB_ENV_SVH
`define MBRX_VCHK_SUB_ENV_SVH

// Integration wrapper reusing valid_checker_mbrx_VC_agent (PASSIVE, MBCLK),
// valid_checker_mbrx_scoreboard, and valid_checker_mbrx_coverage wired through
// mbrx_vchk_tlm_assembler. Note: VC_agt.mon also samples internal Error_Threshold_reg.
class mbrx_vchk_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_vchk_sub_env)

  valid_checker_mbrx_VC_agent     agt;
  valid_checker_mbrx_scoreboard   sb;
  valid_checker_mbrx_coverage     cov;
  mbrx_vchk_tlm_assembler         asm;

  mbrx_top_env_cfg_obj            top_cfg;
  valid_checker_mbrx_VC_agt_cfg_obj agt_cfg;

  function new(string name = "mbrx_vchk_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = valid_checker_mbrx_VC_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.valid_checker_mbrx_vif            = top_cfg.vchk_vif;
    agt_cfg.is_active                         = UVM_PASSIVE;
    agt_cfg.valid_checker_mbrx_VC_has_monitor = 1'b1;
    uvm_config_db#(valid_checker_mbrx_VC_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = valid_checker_mbrx_VC_agent::type_id::create("agt", this);
    asm = mbrx_vchk_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = valid_checker_mbrx_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      cov = valid_checker_mbrx_coverage::type_id::create("cov", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.agt_aport.connect(asm.vc_mon_imp);
    if (top_cfg.leaf_has_scoreboard)
      asm.asm_aport.connect(sb.sb_vc_aexport);
    if (top_cfg.leaf_has_coverage)
      asm.asm_aport.connect(cov.vc_imp);
  endfunction
endclass

`endif // MBRX_VCHK_SUB_ENV_SVH
