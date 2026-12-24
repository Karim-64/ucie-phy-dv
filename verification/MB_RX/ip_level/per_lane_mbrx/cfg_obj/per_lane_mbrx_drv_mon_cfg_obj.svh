`ifndef PER_LANE_MBRX_DRV_MON_CFG_OBJ_SVH
`define PER_LANE_MBRX_DRV_MON_CFG_OBJ_SVH

class per_lane_mbrx_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(per_lane_mbrx_drv_mon_cfg_obj)

  virtual per_lane_mbrx_if #(NUM_LANES) per_lane_mbrx_vif;

  function new(string name = "per_lane_mbrx_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // PER_LANE_MBRX_DRV_MON_CFG_OBJ_SVH
