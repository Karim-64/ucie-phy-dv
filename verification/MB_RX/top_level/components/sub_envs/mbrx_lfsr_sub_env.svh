`ifndef MBRX_LFSR_SUB_ENV_SVH
`define MBRX_LFSR_SUB_ENV_SVH

// Integration wrapper reusing All_Lanes_LFSR_MBRX_agent (PASSIVE, MBCLK),
// All_Lanes_LFSR_MBRX_scoreboard, and All_Lanes_LFSR_MBRX_subscriber.
class mbrx_lfsr_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_lfsr_sub_env)

  All_Lanes_LFSR_MBRX_agent       agt;
  All_Lanes_LFSR_MBRX_scoreboard  sb;
  All_Lanes_LFSR_MBRX_subscriber  sub;
  mbrx_lfsr_tlm_assembler         asm;

  mbrx_top_env_cfg_obj            top_cfg;
  All_Lanes_LFSR_MBRX_agt_cfg_obj agt_cfg;

  function new(string name = "mbrx_lfsr_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = All_Lanes_LFSR_MBRX_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.All_Lanes_LFSR_MBRX_vif         = top_cfg.lfsr_vif;
    agt_cfg.is_active                       = UVM_PASSIVE;
    agt_cfg.All_Lanes_LFSR_MBRX_has_monitor = 1'b1;
    uvm_config_db#(All_Lanes_LFSR_MBRX_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = All_Lanes_LFSR_MBRX_agent::type_id::create("agt", this);
    asm = mbrx_lfsr_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = All_Lanes_LFSR_MBRX_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      sub = All_Lanes_LFSR_MBRX_subscriber::type_id::create("sub", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.agt_aport.connect(asm.lf_mon_imp);
    if (top_cfg.leaf_has_scoreboard)
      asm.asm_aport.connect(sb.sb_aimp);
    if (top_cfg.leaf_has_coverage)
      asm.asm_aport.connect(sub.analysis_export);
  endfunction
endclass

`endif // MBRX_LFSR_SUB_ENV_SVH
