`ifndef PERLANEID_GENERATOR_DRIVER_SVH
`define PERLANEID_GENERATOR_DRIVER_SVH

// PerLaneID_Generator_driver.svh
// Driver for the PerLaneID_Generator sub-environment.
// Drives stimulus on the PerLaneID_Generator virtual interface using PerLaneID_Generator_sequence_item.

class PerLaneID_Generator_driver extends uvm_driver #(PerLaneID_Generator_sequence_item);
  `uvm_component_utils(PerLaneID_Generator_driver)

  PerLaneID_Generator_sequence_item seq_item;
  PerLaneID_Generator_drv_mon_cfg_obj cfg;

  function new(string name = "PerLaneID_Generator_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(PerLaneID_Generator_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PERLANEID_GENERATOR_DRV", "PerLaneID_Generator_drv_mon_cfg_obj not found in config_db for PerLaneID_Generator_driver")
    seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.PerLaneID_Generator_vif.drv_cb);
      cfg.PerLaneID_Generator_vif.drv_cb.PerLaneID_EN <= seq_item.PerLaneID_EN;
      cfg.PerLaneID_Generator_vif.drv_cb.width_degrade_LTSM_Synch <= seq_item.width_degrade_LTSM_Synch;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // PERLANEID_GENERATOR_DRIVER_SVH
