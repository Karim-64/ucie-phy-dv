`ifndef DECODER_SBTX_ENV_CFG_OBJ_SVH
`define DECODER_SBTX_ENV_CFG_OBJ_SVH

class Decoder_SBTX_env_cfg_obj extends uvm_object;
  `uvm_object_utils(Decoder_SBTX_env_cfg_obj)

  // Virtual interfaces (one per agent)
  virtual Decoder_SBTX_control_if#(NC) control_vif;
  virtual Decoder_SBTX_fifo_if#(NC) fifo_vif;
  virtual Decoder_SBTX_uirb_if#(NC) uirb_vif;
  virtual Decoder_SBTX_pe_if#(NC) pe_vif;
  virtual Decoder_SBTX_demux_if#(NC) demux_vif;

  uvm_active_passive_enum active_passive_agents [string];
  bit Decoder_SBTX_has_scoreboard;
  bit Decoder_SBTX_has_coverage;
  bit Decoder_SBTX_has_control_agent;
  bit Decoder_SBTX_has_fifo_agent;
  bit Decoder_SBTX_has_uirb_agent;
  bit Decoder_SBTX_has_pe_agent;
  bit Decoder_SBTX_has_demux_agent;

  function new(string name = "Decoder_SBTX_env_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DECODER_SBTX_ENV_CFG_OBJ_SVH
