`ifndef TIMER_MBRX_DRIVER_SVH
`define TIMER_MBRX_DRIVER_SVH

// Timer_MBRX_driver.svh
// Driver for the Timer_MBRX sub-environment.
// Drives stimulus on the Timer_MBRX virtual interface using Timer_MBRX_sequence_item.

class Timer_MBRX_driver extends uvm_driver #(Timer_MBRX_sequence_item);
  `uvm_component_utils(Timer_MBRX_driver)

  Timer_MBRX_sequence_item seq_item;
  Timer_MBRX_drv_mon_cfg_obj cfg;

  function new(string name = "Timer_MBRX_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Timer_MBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TIMER_MBRX_DRV", "Timer_MBRX_drv_mon_cfg_obj not found in config_db for Timer_MBRX_driver")
    seq_item = Timer_MBRX_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.Timer_MBRX_vif.drv_cb);
      cfg.Timer_MBRX_vif.drv_cb.rst_n <= seq_item.rst_n;
      cfg.Timer_MBRX_vif.drv_cb.start <= seq_item.start;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // TIMER_MBRX_DRIVER_SVH
