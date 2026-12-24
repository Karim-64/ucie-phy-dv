`ifndef ALL_LANES_LFSR_MBRX_DRV_MON_CFG_OBJ_SVH
`define ALL_LANES_LFSR_MBRX_DRV_MON_CFG_OBJ_SVH

class All_Lanes_LFSR_MBRX_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(All_Lanes_LFSR_MBRX_drv_mon_cfg_obj)

  virtual All_Lanes_LFSR_MBRX_if #(LFSR_WIDTH, NUM_LANES) All_Lanes_LFSR_MBRX_vif;

  function new(string name = "All_Lanes_LFSR_MBRX_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // ALL_LANES_LFSR_MBRX_DRV_MON_CFG_OBJ_SVH
