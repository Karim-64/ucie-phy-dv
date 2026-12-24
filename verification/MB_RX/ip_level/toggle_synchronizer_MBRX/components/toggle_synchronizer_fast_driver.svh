`ifndef TOGGLE_SYNCHRONIZER_FAST_DRIVER_SVH
`define TOGGLE_SYNCHRONIZER_FAST_DRIVER_SVH

// toggle_synchronizer_fast_driver.svh
// Driver for the toggle_synchronizer_fast sub-environment.
// Drives stimulus on the toggle_synchronizer_fast virtual interface using toggle_synchronizer_fast_sequence_item.

class toggle_synchronizer_fast_driver extends uvm_driver #(toggle_synchronizer_fast_sequence_item);
  `uvm_component_utils(toggle_synchronizer_fast_driver)

  toggle_synchronizer_fast_sequence_item seq_item;
  toggle_synchronizer_fast_drv_mon_cfg_obj cfg;

  function new(string name = "toggle_synchronizer_fast_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(toggle_synchronizer_fast_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_fast_DRV", "toggle_synchronizer_fast_drv_mon_cfg_obj not found in config_db for toggle_synchronizer_fast_driver")
    seq_item = toggle_synchronizer_fast_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.toggle_synchronizer_fast_vif.drv_cb);
      cfg.toggle_synchronizer_fast_vif.drv_cb.f_rst_n <= seq_item.f_rst_n;
      cfg.toggle_synchronizer_fast_vif.drv_cb.event_in <= seq_item.event_in;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_FAST_DRIVER_SVH
