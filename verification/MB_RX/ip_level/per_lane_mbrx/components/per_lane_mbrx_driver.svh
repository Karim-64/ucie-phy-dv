`ifndef PER_LANE_MBRX_DRIVER_SVH
`define PER_LANE_MBRX_DRIVER_SVH

// per_lane_mbrx_driver.svh
// Driver for the per_lane_mbrx sub-environment.
// Drives stimulus on the per_lane_mbrx virtual interface using per_lane_mbrx_sequence_item.

class per_lane_mbrx_driver extends uvm_driver #(per_lane_mbrx_sequence_item);
  `uvm_component_utils(per_lane_mbrx_driver)

  per_lane_mbrx_sequence_item seq_item;
  per_lane_mbrx_drv_mon_cfg_obj cfg;

  function new(string name = "per_lane_mbrx_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(per_lane_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PER_LANE_MBRX_DRV", "per_lane_mbrx_drv_mon_cfg_obj not found in config_db for per_lane_mbrx_driver")
    seq_item = per_lane_mbrx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.per_lane_mbrx_vif.drv_cb);
      cfg.per_lane_mbrx_vif.drv_cb.RST_n <= seq_item.RST_n;
      cfg.per_lane_mbrx_vif.drv_cb.Width_Degrade_Update <= seq_item.Width_Degrade_Update;
      cfg.per_lane_mbrx_vif.drv_cb.Width_Degrade <= seq_item.Width_Degrade;
      cfg.per_lane_mbrx_vif.drv_cb.LTSM_State <= seq_item.LTSM_State;
      cfg.per_lane_mbrx_vif.drv_cb.Lanes_IDs <= seq_item.Lanes_IDs;
      cfg.per_lane_mbrx_vif.drv_cb.LFSR_Pattern <= seq_item.LFSR_Pattern;
      cfg.per_lane_mbrx_vif.drv_cb.Compare_ip <= seq_item.Compare_ip;
      cfg.per_lane_mbrx_vif.drv_cb.Error_Threshold <= seq_item.Error_Threshold;
      cfg.per_lane_mbrx_vif.drv_cb.Comparison_Type <= seq_item.Comparison_Type;
      cfg.per_lane_mbrx_vif.drv_cb.Comparison_EN <= seq_item.Comparison_EN;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // PER_LANE_MBRX_DRIVER_SVH
