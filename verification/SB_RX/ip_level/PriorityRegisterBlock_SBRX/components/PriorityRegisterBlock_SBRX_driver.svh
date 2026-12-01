`ifndef PRIORITYREGISTERBLOCK_SBRX_DRIVER_SVH
`define PRIORITYREGISTERBLOCK_SBRX_DRIVER_SVH

// PriorityRegisterBlock_SBRX_driver.svh
// Driver for the PriorityRegisterBlock_SBRX sub-environment.
// Drives stimulus on the PriorityRegisterBlock_SBRX virtual interface using PriorityRegisterBlock_SBRX_sequence_item.

class PriorityRegisterBlock_SBRX_driver extends uvm_driver #(PriorityRegisterBlock_SBRX_sequence_item);
  `uvm_component_utils(PriorityRegisterBlock_SBRX_driver)

  PriorityRegisterBlock_SBRX_sequence_item seq_item;
  PriorityRegisterBlock_SBRX_drv_mon_cfg_obj cfg;

  function new(string name = "PriorityRegisterBlock_SBRX_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(PriorityRegisterBlock_SBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PRIORITYREGISTERBLOCK_SBRX_DRV", "PriorityRegisterBlock_SBRX_drv_mon_cfg_obj not found in config_db for PriorityRegisterBlock_SBRX_driver")
    seq_item = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.PriorityRegisterBlock_SBRX_vif.drv_cb);
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.sys_rst <= seq_item.sys_rst;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.completion_pkt_data <= seq_item.completion_pkt_data;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.sync_fifo_data <= seq_item.sync_fifo_data;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.request_pkt_data <= seq_item.request_pkt_data;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.completion_pkt_empty <= seq_item.completion_pkt_empty;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.sync_fifo_empty <= seq_item.sync_fifo_empty;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.request_pkt_empty <= seq_item.request_pkt_empty;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.active_flag <= seq_item.active_flag;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.avail_credit <= seq_item.avail_credit;
      cfg.PriorityRegisterBlock_SBRX_vif.drv_cb.lp_clk_ack <= seq_item.lp_clk_ack;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_DRIVER_SVH
