`ifndef MBRX_TOP_ERR_THRESH_AGT_CFG_OBJ_SVH
`define MBRX_TOP_ERR_THRESH_AGT_CFG_OBJ_SVH

class mbrx_top_err_thresh_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(mbrx_top_err_thresh_agt_cfg_obj)

  virtual mbrx_top_err_thresh_faulty_if#(
    Universal_pkg::NUM_LANES,
    Universal_pkg::ERROR_THRESHOLD_LENGTH
  ) err_thresh_vif;

  uvm_active_passive_enum is_active = UVM_ACTIVE;
  bit has_monitor = 1'b1;

  function new(string name = "mbrx_top_err_thresh_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // MBRX_TOP_ERR_THRESH_AGT_CFG_OBJ_SVH
