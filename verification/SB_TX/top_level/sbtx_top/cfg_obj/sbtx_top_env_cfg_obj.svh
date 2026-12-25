`ifndef SBTX_TOP_ENV_CFG_OBJ_SVH
`define SBTX_TOP_ENV_CFG_OBJ_SVH

class sbtx_top_env_cfg_obj extends uvm_object;
  `uvm_object_utils(sbtx_top_env_cfg_obj)

  // Virtual interfaces - top-level new boundary agents
  virtual sbtx_top_ctrl_if#(NC, FIFO_DEPTH, DATA_WIDTH)      ctrl_vif;
  virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH)      sbrx_sbinit_vif;
  virtual sbtx_top_sbrx_comp_if#(NC, FIFO_DEPTH, DATA_WIDTH) sbrx_comp_vif;
  virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH) sb_serial_vif;

  // Virtual interfaces — reused boundary sub-env agents
  virtual wr_control_sbtx_if#(NC)      wr_control_vif;
  virtual Decoder_SBTX_uirb_if#(NC)    decoder_uirb_vif;
  virtual pe_sbtx_in_if#(DATA_WIDTH)   pe_phy_vif;

  // Virtual interfaces — output-only passive bound sub-env agents (+ passive Decoder FIFO & PE D2D)
  virtual FIFO_SBTX_if#(FIFO_WIDTH, FIFO_DEPTH) fifo_vif;
  virtual Decoder_SBTX_fifo_if#(NC)             decoder_fifo_vif;
  virtual Decoder_SBTX_pe_if#(NC)               decoder_pe_vif;
  virtual Decoder_SBTX_demux_if#(NC)            decoder_demux_vif;
  virtual pe_sbtx_in_if#(DATA_WIDTH)            pe_d2d_vif;
  virtual pe_sbtx_out_if#(DATA_WIDTH)           pe_fifo_vif;
  virtual fsm_sbtx_if                           fsm_vif;

  uvm_active_passive_enum active_passive_agents [string];
  bit sbtx_top_has_scoreboard;
  bit sbtx_top_has_coverage;
  bit sbtx_top_has_ctrl_agent;
  bit sbtx_top_has_sbrx_sbinit_agent;
  bit sbtx_top_has_sbrx_comp_agent;
  bit sbtx_top_has_sb_serial_agent;

  // phased bring-up : 0 = boundary agents only, 1 = enable passive IP checkers
  bit enable_ip_envs = 1'b0;

  function new(string name = "sbtx_top_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // SBTX_TOP_ENV_CFG_OBJ_SVH
