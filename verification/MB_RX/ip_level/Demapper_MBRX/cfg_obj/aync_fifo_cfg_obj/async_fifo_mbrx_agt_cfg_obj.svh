`ifndef ASYNC_FIFO_MBRX_AGT_CFG_OBJ_SVH
`define ASYNC_FIFO_MBRX_AGT_CFG_OBJ_SVH

class async_fifo_mbrx_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(async_fifo_mbrx_agt_cfg_obj);

  virtual async_fifo_mbrx_if#(W_D_SIZE, R_D_SIZE_Bytes) async_fifo_mbrx_vif;
  uvm_active_passive_enum is_active;
  bit async_fifo_mbrx_has_monitor;

  function new(string name = "async_fifo_mbrx_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // ASYNC_FIFO_MBRX_AGT_CFG_OBJ_SVH
