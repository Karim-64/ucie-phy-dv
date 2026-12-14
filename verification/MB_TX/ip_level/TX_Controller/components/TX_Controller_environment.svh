`ifndef TX_CONTROLLER_ENVIRONMENT_SVH
`define TX_CONTROLLER_ENVIRONMENT_SVH

class TX_Controller_environment extends uvm_env;
  `uvm_component_utils(TX_Controller_environment)

  TX_Controller_agent agt;
  TX_Controller_scoreboard sb;
  TX_Controller_subscriber sub;

  TX_Controller_env_cfg_obj cfg;
  TX_Controller_agt_cfg_obj agt_cfg;

  uvm_analysis_port#(TX_Controller_mon_sequence_item) TX_Controller_env_aport;

  function new(string name = "TX_Controller_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    TX_Controller_env_aport = new("TX_Controller_env_aport", this);

    if (!uvm_config_db#(TX_Controller_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TX_CONTROLLER_ENV", "TX_Controller_env_cfg_obj not found in config_db for TX_Controller_environment")

    if (cfg.TX_Controller_has_agent) begin
      agt_cfg = TX_Controller_agt_cfg_obj::type_id::create("agt_cfg");
      agt_cfg.TX_Controller_vif = cfg.TX_Controller_vif;
      agt_cfg.VALTRAIN_Generator_bfm_vif = cfg.VALTRAIN_Generator_bfm_vif;
      agt_cfg.Byte_Mapper_bfm_vif = cfg.Byte_Mapper_bfm_vif;
      agt_cfg.PerLaneID_Generator_bfm_vif = cfg.PerLaneID_Generator_bfm_vif;
      agt_cfg.is_active = cfg.active_passive_agents["TX_Controller"];

      uvm_config_db#(TX_Controller_agt_cfg_obj)::set(this, "agt", "cfg", agt_cfg);
    end

    if (cfg.TX_Controller_has_agent)
      agt = TX_Controller_agent::type_id::create("agt", this);

    if (cfg.TX_Controller_has_scoreboard)
      sb = TX_Controller_scoreboard::type_id::create("sb", this);

    if (cfg.TX_Controller_has_subscriber)
      sub = TX_Controller_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.TX_Controller_has_agent) begin
      if (cfg.TX_Controller_has_scoreboard)
        agt.agt_aport.connect(sb.TX_Controller_analysis_export);

      if (cfg.TX_Controller_has_subscriber)
        agt.agt_aport.connect(sub.analysis_export);

      agt.agt_aport.connect(TX_Controller_env_aport);
    end
  endfunction
endclass

`endif // TX_CONTROLLER_ENVIRONMENT_SVH
