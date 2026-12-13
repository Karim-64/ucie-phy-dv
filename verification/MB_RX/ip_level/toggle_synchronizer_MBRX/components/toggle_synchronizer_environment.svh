`ifndef TOGGLE_SYNCHRONIZER_ENVIRONMENT_SVH
`define TOGGLE_SYNCHRONIZER_ENVIRONMENT_SVH

class toggle_synchronizer_environment extends uvm_env;
  `uvm_component_utils(toggle_synchronizer_environment)

  toggle_synchronizer_slow_agent slow_agt;
  toggle_synchronizer_fast_agent fast_agt;
  toggle_synchronizer_virtual_sequencer v_seqr;
  toggle_synchronizer_scoreboard sb;
  toggle_synchronizer_subscriber sub;

  toggle_synchronizer_env_cfg_obj cfg;
  toggle_synchronizer_slow_agt_cfg_obj slow_agt_cfg;
  toggle_synchronizer_fast_agt_cfg_obj fast_agt_cfg;

  function new(string name = "toggle_synchronizer_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(toggle_synchronizer_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_SLOW_ENV", "toggle_synchronizer_env_cfg_obj not found in config_db for toggle_synchronizer_environment")

    if (cfg.toggle_synchronizer_slow_has_agent) begin
      slow_agt_cfg = toggle_synchronizer_slow_agt_cfg_obj::type_id::create("slow_agt_cfg");
      slow_agt_cfg.toggle_synchronizer_slow_vif = cfg.toggle_synchronizer_slow_vif;
      slow_agt_cfg.is_active = cfg.slow_active_passive_agents;

      uvm_config_db#(toggle_synchronizer_slow_agt_cfg_obj)::set(this, "slow_agt", "slow_cfg", slow_agt_cfg);
    end

    if (cfg.toggle_synchronizer_fast_has_agent) begin
      fast_agt_cfg = toggle_synchronizer_fast_agt_cfg_obj::type_id::create("fast_agt_cfg");
      fast_agt_cfg.toggle_synchronizer_fast_vif = cfg.toggle_synchronizer_fast_vif;
      fast_agt_cfg.is_active = cfg.fast_active_passive_agents;

      uvm_config_db#(toggle_synchronizer_fast_agt_cfg_obj)::set(this, "fast_agt", "fast_cfg", fast_agt_cfg);
    end

    if (cfg.toggle_synchronizer_slow_has_agent)
      slow_agt = toggle_synchronizer_slow_agent::type_id::create("slow_agt", this);

    if (cfg.toggle_synchronizer_fast_has_agent)
      fast_agt = toggle_synchronizer_fast_agent::type_id::create("fast_agt", this);

    if (cfg.toggle_synchronizer_has_scoreboard)
      sb = toggle_synchronizer_scoreboard::type_id::create("sb", this);

    if (cfg.toggle_synchronizer_has_subscriber)
      sub = toggle_synchronizer_subscriber::type_id::create("sub", this);

    if (cfg.toggle_synchronizer_slow_has_agent || cfg.toggle_synchronizer_fast_has_agent)
      v_seqr = toggle_synchronizer_virtual_sequencer::type_id::create("v_seqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.toggle_synchronizer_slow_has_agent) begin
      if (cfg.slow_active_passive_agents == UVM_ACTIVE)
        v_seqr.slow_seqr = slow_agt.seqr;

      if (cfg.toggle_synchronizer_has_scoreboard)
        slow_agt.agt_aport.connect(sb.slow_imp);

      if (cfg.toggle_synchronizer_has_subscriber)
        slow_agt.agt_aport.connect(sub.slow_imp);
    end

    if (cfg.toggle_synchronizer_fast_has_agent) begin
      if (cfg.fast_active_passive_agents == UVM_ACTIVE)
          v_seqr.fast_seqr = fast_agt.seqr;
        
      if (cfg.toggle_synchronizer_has_scoreboard)
        fast_agt.agt_aport.connect(sb.fast_imp);

      if (cfg.toggle_synchronizer_has_subscriber)
        fast_agt.agt_aport.connect(sub.fast_imp);
    end
  endfunction
endclass

`endif // TOGGLE_SYNCHRONIZER_ENVIRONMENT_SVH
