`ifndef TOGGLE_SYNCHRONIZER_SLOW_DRIVER_SVH
`define TOGGLE_SYNCHRONIZER_SLOW_DRIVER_SVH

// toggle_synchronizer_slow_driver.svh
// Driver for the toggle_synchronizer_slow sub-environment.
// Drives stimulus on the toggle_synchronizer_slow virtual interface using toggle_synchronizer_slow_sequence_item.

class toggle_synchronizer_slow_driver extends uvm_driver #(toggle_synchronizer_slow_sequence_item);
  `uvm_component_utils(toggle_synchronizer_slow_driver)

  toggle_synchronizer_slow_sequence_item seq_item;
  toggle_synchronizer_slow_drv_mon_cfg_obj cfg;

  function new(string name = "toggle_synchronizer_slow_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(toggle_synchronizer_slow_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_SLOW_DRV", "toggle_synchronizer_slow_drv_mon_cfg_obj not found in config_db for toggle_synchronizer_slow_driver")
    seq_item = toggle_synchronizer_slow_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.toggle_synchronizer_slow_vif.drv_cb);
      cfg.toggle_synchronizer_slow_vif.drv_cb.s_rst_n <= seq_item.s_rst_n;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_SLOW_DRIVER_SVH
