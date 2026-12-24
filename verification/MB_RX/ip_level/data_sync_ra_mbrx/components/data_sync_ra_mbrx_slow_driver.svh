`ifndef DATA_SYNC_RA_MBRX_SLOW_DRIVER_SVH
`define DATA_SYNC_RA_MBRX_SLOW_DRIVER_SVH

class data_sync_ra_mbrx_slow_driver extends uvm_driver #(data_sync_ra_mbrx_sequence_item);
  `uvm_component_utils(data_sync_ra_mbrx_slow_driver)

  data_sync_ra_mbrx_sequence_item seq_item;
  data_sync_ra_mbrx_drv_mon_cfg_obj cfg;

  function new(string name = "data_sync_ra_mbrx_slow_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(data_sync_ra_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DATA_SYNC_RA_MBRX_DRV", "data_sync_ra_mbrx_drv_mon_cfg_obj not found in config_db for data_sync_ra_mbrx_slow_driver")
    seq_item = data_sync_ra_mbrx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);
      @(cfg.data_sync_ra_mbrx_vif.slow_drv_cb);
      cfg.data_sync_ra_mbrx_vif.slow_drv_cb.slow_reset <= seq_item.slow_reset;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // DATA_SYNC_RA_MBRX_SLOW_DRIVER_SVH
