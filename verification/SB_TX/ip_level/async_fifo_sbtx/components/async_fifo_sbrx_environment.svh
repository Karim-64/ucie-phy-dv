`ifndef ASYNC_FIFO_SBRX_ENVIRONMENT_SVH
`define ASYNC_FIFO_SBRX_ENVIRONMENT_SVH

class async_fifo_sbrx_environment extends uvm_env;
  `uvm_component_utils(async_fifo_sbrx_environment)

  async_fifo_sbrx_read_agent read_agt;
  async_fifo_sbrx_write_agent write_agt;
  async_fifo_sbrx_scoreboard sb;
  async_fifo_sbrx_subscriber sub;

  async_fifo_sbrx_env_cfg_obj cfg;
  async_fifo_sbrx_agt_cfg_obj read_agt_cfg, write_agt_cfg;
  async_fifo_sbrx_virtual_sequencer vseqr;
  uvm_analysis_port#(async_fifo_sbrx_sequence_item) async_fifo_sbrx_env_aport;


  function new(string name = "async_fifo_sbrx_environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    async_fifo_sbrx_env_aport = new("async_fifo_sbrx_env_aport", this);
    vseqr = async_fifo_sbrx_virtual_sequencer::type_id::create("vseqr", this);

    if (!uvm_config_db#(async_fifo_sbrx_env_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ASYNC_FIFO_SBRX_ENV", "async_fifo_sbrx_env_cfg_obj not found in config_db for asyncfifo_sbrx_environment")

    if (cfg.async_fifo_sbrx_has_agent) begin
      read_agt_cfg = async_fifo_sbrx_agt_cfg_obj::type_id::create("read_agt_cfg");
      write_agt_cfg = async_fifo_sbrx_agt_cfg_obj::type_id::create("write_agt_cfg");
      read_agt_cfg.async_fifo_sbrx_vif = cfg.async_fifo_sbrx_vif;
      read_agt_cfg.is_active = cfg.active_passive_agents["async_fifo_sbrx_read"];
      write_agt_cfg.async_fifo_sbrx_vif = cfg.async_fifo_sbrx_vif;
      write_agt_cfg.is_active = cfg.active_passive_agents["async_fifo_sbrx_write"];

      uvm_config_db#(async_fifo_sbrx_agt_cfg_obj)::set(this, "write_agt", "cfg", write_agt_cfg);
      uvm_config_db#(async_fifo_sbrx_agt_cfg_obj)::set(this, "read_agt", "cfg", read_agt_cfg);
    end

    if (cfg.async_fifo_sbrx_has_agent) begin
      read_agt = async_fifo_sbrx_read_agent::type_id::create("read_agt", this);
      write_agt = async_fifo_sbrx_write_agent::type_id::create("write_agt", this);
    end

    if (cfg.async_fifo_sbrx_has_scoreboard)
      sb = async_fifo_sbrx_scoreboard::type_id::create("sb", this);

    if (cfg.async_fifo_sbrx_has_subscriber)
      sub = async_fifo_sbrx_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (cfg.async_fifo_sbrx_has_agent && cfg.async_fifo_sbrx_has_scoreboard) begin
      read_agt.agt_aport.connect(sb.sb_fifo_read.analysis_export);

      write_agt.agt_aport.connect(sb.sb_fifo_write.analysis_export);

    end
   
      write_agt.agt_aport.connect(sub.sb_fifo_write.analysis_export);
      read_agt.agt_aport.connect(sub.sb_fifo_read.analysis_export);
  vseqr.wr_seqr = write_agt.seqr;
  vseqr.rd_seqr = read_agt.seqr;

  endfunction
endclass

`endif // ASYNC_FIFO_SBRX_ENVIRONMENT_SVH
