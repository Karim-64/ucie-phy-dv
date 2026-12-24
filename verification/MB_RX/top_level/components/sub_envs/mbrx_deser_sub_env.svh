`ifndef MBRX_DESER_SUB_ENV_SVH
`define MBRX_DESER_SUB_ENV_SVH

// Integration wrapper reusing all_lanes_deserializers_mbrx_agent (PASSIVE, MBCLK),
// all_lanes_deserializers_mbrx_scoreboard, and all_lanes_deserializers_mbrx_subscriber.
class mbrx_deser_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_deser_sub_env)

  all_lanes_deserializers_mbrx_agent       agt;
  all_lanes_deserializers_mbrx_scoreboard  sb;
  all_lanes_deserializers_mbrx_subscriber  sub;
  mbrx_deser_tlm_assembler                 asm;

  mbrx_top_env_cfg_obj                     top_cfg;
  all_lanes_deserializers_mbrx_agt_cfg_obj agt_cfg;

  function new(string name = "mbrx_deser_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = all_lanes_deserializers_mbrx_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.all_lanes_deserializers_mbrx_vif         = top_cfg.deser_vif;
    agt_cfg.is_active                                = UVM_PASSIVE;
    agt_cfg.all_lanes_deserializers_mbrx_has_monitor = 1'b1;
    uvm_config_db#(all_lanes_deserializers_mbrx_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = all_lanes_deserializers_mbrx_agent::type_id::create("agt", this);
    asm = mbrx_deser_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = all_lanes_deserializers_mbrx_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      sub = all_lanes_deserializers_mbrx_subscriber::type_id::create("sub", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.agt_aport.connect(asm.ds_mon_imp);
    if (top_cfg.leaf_has_scoreboard)
      asm.asm_aport.connect(sb.sb_aimp);
    if (top_cfg.leaf_has_coverage)
      asm.asm_aport.connect(sub.analysis_export);
  endfunction
endclass

`endif // MBRX_DESER_SUB_ENV_SVH
