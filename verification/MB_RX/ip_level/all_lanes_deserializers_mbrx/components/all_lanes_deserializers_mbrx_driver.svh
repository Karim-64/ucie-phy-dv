`ifndef ALL_LANES_DESERIALIZERS_MBRX_DRIVER_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_DRIVER_SVH

// all_lanes_deserializers_mbrx_driver.svh
// Driver for the all_lanes_deserializers_mbrx sub-environment.
// Drives stimulus on the all_lanes_deserializers_mbrx virtual interface using all_lanes_deserializers_mbrx_sequence_item.

class all_lanes_deserializers_mbrx_driver extends uvm_driver #(all_lanes_deserializers_mbrx_sequence_item);
  `uvm_component_utils(all_lanes_deserializers_mbrx_driver)

  all_lanes_deserializers_mbrx_sequence_item seq_item;
  all_lanes_deserializers_mbrx_drv_mon_cfg_obj cfg;

  function new(string name = "all_lanes_deserializers_mbrx_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(all_lanes_deserializers_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_DESERIALIZERS_MBRX_DRV", "all_lanes_deserializers_mbrx_drv_mon_cfg_obj not found in config_db for all_lanes_deserializers_mbrx_driver")
    seq_item = all_lanes_deserializers_mbrx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.all_lanes_deserializers_mbrx_vif.drv_cb);
      cfg.all_lanes_deserializers_mbrx_vif.drv_cb.RST_n <= seq_item.RST_n;
      cfg.all_lanes_deserializers_mbrx_vif.drv_cb.Deserializer_EN1 <= seq_item.Deserializer_EN1;
      cfg.all_lanes_deserializers_mbrx_vif.drv_cb.Deserializer_EN2 <= seq_item.Deserializer_EN2;
      cfg.all_lanes_deserializers_mbrx_vif.drv_cb.Data_Lanes <= seq_item.Data_Lanes;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_DRIVER_SVH
