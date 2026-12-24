`ifndef DEMAPPER_MBRX_LCLK_AGT_CFG_OBJ_SVH
`define DEMAPPER_MBRX_LCLK_AGT_CFG_OBJ_SVH

class Demapper_MBRX_LCLK_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(Demapper_MBRX_LCLK_agt_cfg_obj)

  virtual Demapper_MBRX_lclk_out_if#(W_D_SIZE, R_D_SIZE_Bytes) Demapper_MBRX_vif;
  uvm_active_passive_enum is_active = UVM_PASSIVE;
  bit Demapper_MBRX_LCLK_has_monitor;

  function new(string name = "Demapper_MBRX_LCLK_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DEMAPPER_MBRX_LCLK_AGT_CFG_OBJ_SVH
