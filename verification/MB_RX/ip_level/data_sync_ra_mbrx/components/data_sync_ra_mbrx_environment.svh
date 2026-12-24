
`ifndef DATA_SYNC_RA_MBRX_ENVIRONMENT_SVH
`define DATA_SYNC_RA_MBRX_ENVIRONMENT_SVH

class data_sync_ra_mbrx_environment extends uvm_env;
  `uvm_component_utils(data_sync_ra_mbrx_environment)

  data_sync_ra_mbrx_fast_agent fast_agt;
  data_sync_ra_mbrx_slow_agent slow_agt;

  data_sync_ra_mbrx_parent_sequencer parent_seqr;

  data_sync_ra_mbrx_scoreboard sb;
  data_sync_ra_mbrx_subscriber sub;

  data_sync_ra_mbrx_env_cfg_obj cfg;

  data_sync_ra_mbrx_agt_cfg_obj fast_agt_cfg;
  data_sync_ra_mbrx_agt_cfg_obj slow_agt_cfg;


  function new(string name = "data_sync_ra_mbrx_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction


  function void build_phase(uvm_phase phase);
    super.build_phase(phase);


    if (!uvm_config_db#(data_sync_ra_mbrx_env_cfg_obj)::get(
          this, "", "cfg", cfg))
      `uvm_fatal("DATA_SYNC_RA_MBRX_ENV",
                 "data_sync_ra_mbrx_env_cfg_obj not found in config_db")

    // Fast agent configuration
    fast_agt_cfg =
      data_sync_ra_mbrx_agt_cfg_obj::type_id::create("fast_agt_cfg");

    fast_agt_cfg.data_sync_ra_mbrx_vif = cfg.data_sync_ra_mbrx_vif;
    fast_agt_cfg.is_active =
      cfg.active_passive_agents["data_sync_ra_mbrx_fast"];

    uvm_config_db#(data_sync_ra_mbrx_agt_cfg_obj)::set(
      this, "fast_agt", "cfg", fast_agt_cfg
    );


    // Slow agent configuration
    slow_agt_cfg =
      data_sync_ra_mbrx_agt_cfg_obj::type_id::create("slow_agt_cfg");

    slow_agt_cfg.data_sync_ra_mbrx_vif = cfg.data_sync_ra_mbrx_vif;
    slow_agt_cfg.is_active =
      cfg.active_passive_agents["data_sync_ra_mbrx_slow"];

    uvm_config_db#(data_sync_ra_mbrx_agt_cfg_obj)::set(
      this, "slow_agt", "cfg", slow_agt_cfg
    );

    if (cfg.data_sync_ra_mbrx_has_agent) begin
      fast_agt = data_sync_ra_mbrx_fast_agent::type_id::create("fast_agt", this);
      slow_agt = data_sync_ra_mbrx_slow_agent::type_id::create("slow_agt", this);
    end

    // Parent sequencer
    parent_seqr =
      data_sync_ra_mbrx_parent_sequencer::type_id::create(
        "parent_seqr", this
      );

    if (cfg.data_sync_ra_mbrx_has_scoreboard)
      sb = data_sync_ra_mbrx_scoreboard::type_id::create("sb", this);

    if (cfg.data_sync_ra_mbrx_has_subscriber)
      sub = data_sync_ra_mbrx_subscriber::type_id::create("sub", this);

  endfunction


  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.data_sync_ra_mbrx_has_agent) begin

      // Connect agent sequencers to the parent sequencer.
      parent_seqr.fast_sqr = fast_agt.seqr;
      parent_seqr.slow_sqr = slow_agt.seqr;

      // -----------------------------------------------------------
      // Fast monitor connections
      // -----------------------------------------------------------
      if (cfg.data_sync_ra_mbrx_has_scoreboard)
        fast_agt.agt_aport.connect(sb.fast_aexport);

      if (cfg.data_sync_ra_mbrx_has_subscriber)
        fast_agt.agt_aport.connect(sub.fast_analysis_export);


      // -----------------------------------------------------------
      // Slow monitor connections
      // -----------------------------------------------------------
      if (cfg.data_sync_ra_mbrx_has_scoreboard)
        slow_agt.agt_aport.connect(sb.slow_aexport);

      if (cfg.data_sync_ra_mbrx_has_subscriber)
        slow_agt.agt_aport.connect(sub.slow_analysis_export);

    end
  endfunction

endclass

`endif // DATA_SYNC_RA_MBRX_ENVIRONMENT_SVH
