`ifndef VALTRAIN_GENERATOR_DRIVER_SVH
`define VALTRAIN_GENERATOR_DRIVER_SVH

// VALTRAIN_Generator_driver.svh
// Driver for the VALTRAIN_Generator sub-environment.
// Drives stimulus on the VALTRAIN_Generator virtual interface using VALTRAIN_Generator_sequence_item.

class VALTRAIN_Generator_driver extends uvm_driver #(VALTRAIN_Generator_sequence_item);
  `uvm_component_utils(VALTRAIN_Generator_driver)

  VALTRAIN_Generator_sequence_item seq_item;
  VALTRAIN_Generator_drv_mon_cfg_obj cfg;

  function new(string name = "VALTRAIN_Generator_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(VALTRAIN_Generator_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALTRAIN_GENERATOR_DRV", "VALTRAIN_Generator_drv_mon_cfg_obj not found in config_db for VALTRAIN_Generator_driver")
    seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.VALTRAIN_Generator_vif.drv_cb);
      cfg.VALTRAIN_Generator_vif.drv_cb.VALTRAIN_EN <= seq_item.VALTRAIN_EN;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // VALTRAIN_GENERATOR_DRIVER_SVH
