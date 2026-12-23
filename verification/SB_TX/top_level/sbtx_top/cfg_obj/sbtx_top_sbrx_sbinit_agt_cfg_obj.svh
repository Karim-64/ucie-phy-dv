`ifndef SBTX_TOP_SBRX_SBINIT_AGT_CFG_OBJ_SVH
`define SBTX_TOP_SBRX_SBINIT_AGT_CFG_OBJ_SVH

class sbtx_top_sbrx_sbinit_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(sbtx_top_sbrx_sbinit_agt_cfg_obj)

  virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH) sbtx_top_vif;
  uvm_active_passive_enum is_active;
  bit sbtx_top_sbrx_sbinit_has_monitor;

  function new(string name = "sbtx_top_sbrx_sbinit_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // SBTX_TOP_SBRX_SBINIT_AGT_CFG_OBJ_SVH
