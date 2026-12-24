`ifndef DEMAPPER_MBRX_LCLK_DRIVER_SVH
`define DEMAPPER_MBRX_LCLK_DRIVER_SVH

class Demapper_MBRX_LCLK_driver extends uvm_driver #(Demapper_MBRX_LCLK_sequence_item);
  `uvm_component_utils(Demapper_MBRX_LCLK_driver)

  Demapper_MBRX_LCLK_sequence_item seq_item;
  Demapper_MBRX_LCLK_drv_mon_cfg_obj cfg;

  function new(string name = "Demapper_MBRX_LCLK_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Demapper_MBRX_LCLK_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_LCLK_DRV", "Demapper_MBRX_LCLK_drv_mon_cfg_obj not found in config_db for Demapper_MBRX_LCLK_driver")
    seq_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    cfg.Demapper_MBRX_vif.drv_cb.l_rst_n <= 1'b0;
    forever begin
      seq_item_port.get_next_item(seq_item);
      @(cfg.Demapper_MBRX_vif.drv_cb);
      cfg.Demapper_MBRX_vif.drv_cb.l_rst_n <= seq_item.l_rst_n;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_LCLK_DRIVER_SVH
