`ifndef FIFO_SBTX_DRIVER_SVH
`define FIFO_SBTX_DRIVER_SVH

// FIFO_SBTX_driver.svh
// Driver for the FIFO_SBTX sub-environment.
// Drives stimulus on the FIFO_SBTX virtual interface using FIFO_SBTX_sequence_item.

class FIFO_SBTX_driver extends uvm_driver #(FIFO_SBTX_sequence_item);
  `uvm_component_utils(FIFO_SBTX_driver)

  FIFO_SBTX_sequence_item seq_item;
  FIFO_SBTX_drv_mon_cfg_obj cfg;

  function new(string name = "FIFO_SBTX_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(FIFO_SBTX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FIFO_SBTX_DRV", "FIFO_SBTX_drv_mon_cfg_obj not found in config_db for FIFO_SBTX_driver")
    seq_item = FIFO_SBTX_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.FIFO_SBTX_vif.drv_cb);
      cfg.FIFO_SBTX_vif.drv_cb.rst_n <= seq_item.rst_n;
      cfg.FIFO_SBTX_vif.drv_cb.wr_en <= seq_item.wr_en;
      cfg.FIFO_SBTX_vif.drv_cb.rd_en <= seq_item.rd_en;
      cfg.FIFO_SBTX_vif.drv_cb.data_in <= seq_item.data_in;
      cfg.FIFO_SBTX_vif.drv_cb.data_marker <= seq_item.data_marker;
      cfg.FIFO_SBTX_vif.drv_cb.reg_acc_marker <= seq_item.reg_acc_marker;
      cfg.FIFO_SBTX_vif.drv_cb.reg_acc_data_marker <= seq_item.reg_acc_data_marker;
      cfg.FIFO_SBTX_vif.drv_cb.comp_marker <= seq_item.comp_marker;
      cfg.FIFO_SBTX_vif.drv_cb.req_resp_marker <= seq_item.req_resp_marker;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // FIFO_SBTX_DRIVER_SVH
