`ifndef DECODER_SBTX_UIRB_DRV_MON_CFG_OBJ_SVH
`define DECODER_SBTX_UIRB_DRV_MON_CFG_OBJ_SVH

class Decoder_SBTX_uirb_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(Decoder_SBTX_uirb_drv_mon_cfg_obj)

  virtual Decoder_SBTX_uirb_if#(NC) Decoder_SBTX_vif;

  function new(string name = "Decoder_SBTX_uirb_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DECODER_SBTX_UIRB_DRV_MON_CFG_OBJ_SVH
