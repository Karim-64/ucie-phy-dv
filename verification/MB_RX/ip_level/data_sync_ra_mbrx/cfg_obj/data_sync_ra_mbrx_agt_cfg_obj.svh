`ifndef DATA_SYNC_RA_MBRX_AGT_CFG_OBJ_SVH
`define DATA_SYNC_RA_MBRX_AGT_CFG_OBJ_SVH

class data_sync_ra_mbrx_agt_cfg_obj extends uvm_object;
  `uvm_object_utils(data_sync_ra_mbrx_agt_cfg_obj);

  virtual data_sync_ra_mbrx_if#(WIDTH) data_sync_ra_mbrx_vif;
  uvm_active_passive_enum is_active;
  bit data_sync_ra_mbrx_has_monitor;

  function new(string name = "data_sync_ra_mbrx_agt_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DATA_SYNC_RA_MBRX_AGT_CFG_OBJ_SVH
