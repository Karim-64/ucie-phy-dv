`ifndef DECODER_SBTX_CONTROL_AGT_CFG_OBJ_SVH
`define DECODER_SBTX_CONTROL_AGT_CFG_OBJ_SVH

class Decoder_SBTX_control_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(Decoder_SBTX_control_agt_cfg_obj)

  virtual Decoder_SBTX_control_if#(NC) Decoder_SBTX_vif;
  uvm_active_passive_enum is_active;
  bit Decoder_SBTX_control_has_monitor;

  function new(string name = "Decoder_SBTX_control_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DECODER_SBTX_CONTROL_AGT_CFG_OBJ_SVH
