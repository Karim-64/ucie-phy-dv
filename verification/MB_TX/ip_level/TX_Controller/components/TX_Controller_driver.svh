`ifndef TX_CONTROLLER_DRIVER_SVH
`define TX_CONTROLLER_DRIVER_SVH

// TX_Controller_driver.svh
// Driver for the TX_Controller sub-environment.
// Drives stimulus on the TX_Controller virtual interface using TX_Controller_driver_sequence_item.

class TX_Controller_driver extends uvm_driver #(TX_Controller_driver_sequence_item);
  `uvm_component_utils(TX_Controller_driver)

  TX_Controller_driver_sequence_item seq_item;
  TX_Controller_drv_mon_cfg_obj cfg;

  function new(string name = "TX_Controller_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(TX_Controller_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TX_CONTROLLER_DRV", "TX_Controller_drv_mon_cfg_obj not found in config_db for TX_Controller_driver")
    seq_item = TX_Controller_driver_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.TX_Controller_vif.drv_cb);
      cfg.TX_Controller_vif.drv_cb.Opcode_Synch <= seq_item.Opcode_Synch;
      cfg.TX_Controller_vif.drv_cb.RST_n <= seq_item.RST_n;
      cfg.TX_Controller_vif.drv_cb.Start_LTSM_Synch <= seq_item.Start_LTSM_Synch;
      cfg.TX_Controller_vif.drv_cb.EMPTY <= seq_item.EMPTY;
      cfg.TX_Controller_vif.drv_cb.EMPTY_2 <= seq_item.EMPTY_2;
      cfg.TX_Controller_vif.drv_cb.width_degrade_LTSM_Synch <= seq_item.width_degrade_LTSM_Synch;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // TX_CONTROLLER_DRIVER_SVH
