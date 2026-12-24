`ifndef MBRX_DEMAPPER_SUB_ENV_SVH
`define MBRX_DEMAPPER_SUB_ENV_SVH

// Integration wrapper reusing Demapper_MBRX_LCLK_monitor/sequencer (REACTIVE, LCLK),
// Demapper_MBRX_scoreboard, and Demapper_MBRX_coverage via mbrx_demapper_tlm_assembler.
// Ignores unconnected Async FIFO o_full and o_empty outputs.
class mbrx_demapper_sub_env extends uvm_env;
  `uvm_component_utils(mbrx_demapper_sub_env)

  mbrx_top_demapper_reactive_agent agt;
  Demapper_MBRX_scoreboard         sb;
  Demapper_MBRX_coverage           cov;
  mbrx_demapper_tlm_assembler      asm;

  mbrx_top_env_cfg_obj             top_cfg;
  Demapper_MBRX_LCLK_agt_cfg_obj   agt_cfg;

  function new(string name = "mbrx_demapper_sub_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_env_cfg_obj)::get(this, "", "top_cfg", top_cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_env_cfg_obj not found in config_db")

    agt_cfg = Demapper_MBRX_LCLK_agt_cfg_obj::type_id::create("agt_cfg");
    agt_cfg.Demapper_MBRX_vif              = top_cfg.demapper_lclk_vif;
    agt_cfg.is_active                      = UVM_PASSIVE;
    agt_cfg.Demapper_MBRX_LCLK_has_monitor = 1'b1;
    uvm_config_db#(Demapper_MBRX_LCLK_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);

    agt = mbrx_top_demapper_reactive_agent::type_id::create("agt", this);
    asm = mbrx_demapper_tlm_assembler::type_id::create("asm", this);
    if (top_cfg.leaf_has_scoreboard)
      sb  = Demapper_MBRX_scoreboard::type_id::create("sb", this);
    if (top_cfg.leaf_has_coverage)
      cov = Demapper_MBRX_coverage::type_id::create("cov", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.agt_aport.connect(asm.lclk_mon_imp);
    if (top_cfg.leaf_has_scoreboard) begin
      asm.mb_asm_aport.connect(sb.sb_mb_aexport);
      asm.lclk_asm_aport.connect(sb.sb_lclk_aexport);
    end
    if (top_cfg.leaf_has_coverage) begin
      asm.mb_asm_aport.connect(cov.mb_imp);
      asm.lclk_asm_aport.connect(cov.lclk_imp);
    end
  endfunction
endclass

`endif // MBRX_DEMAPPER_SUB_ENV_SVH
