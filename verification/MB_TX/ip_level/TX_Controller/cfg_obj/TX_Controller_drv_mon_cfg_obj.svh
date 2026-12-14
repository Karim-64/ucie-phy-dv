`ifndef TX_CONTROLLER_DRV_MON_CFG_OBJ_SVH
`define TX_CONTROLLER_DRV_MON_CFG_OBJ_SVH

class TX_Controller_drv_mon_cfg_obj extends uvm_object;
  `uvm_object_utils(TX_Controller_drv_mon_cfg_obj)

  virtual TX_Controller_if #() TX_Controller_vif;
  virtual VALTRAIN_Generator_bfm_if VALTRAIN_Generator_bfm_vif;
  virtual Byte_Mapper_bfm_if Byte_Mapper_bfm_vif;
  virtual PerLaneID_Generator_bfm_if PerLaneID_Generator_bfm_vif;

  function new(string name = "TX_Controller_drv_mon_cfg_obj");
    super.new(name);
  endfunction
endclass

`endif // TX_CONTROLLER_DRV_MON_CFG_OBJ_SVH
