`ifndef DATA_SYNC_RA_MBRX_DRV_MON_CFG_OBJ_SVH
`define DATA_SYNC_RA_MBRX_DRV_MON_CFG_OBJ_SVH

class data_sync_ra_mbrx_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(data_sync_ra_mbrx_drv_mon_cfg_obj)

  virtual data_sync_ra_mbrx_if #(WIDTH) data_sync_ra_mbrx_vif;

  function new(string name = "data_sync_ra_mbrx_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // DATA_SYNC_RA_MBRX_DRV_MON_CFG_OBJ_SVH
