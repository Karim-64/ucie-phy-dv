`ifndef SBTX_TOP_SBRX_SBINIT_DRIVER_SVH
`define SBTX_TOP_SBRX_SBINIT_DRIVER_SVH

class sbtx_top_sbrx_sbinit_driver extends uvm_driver #(sbtx_top_sbrx_sbinit_sequence_item);
  `uvm_component_utils(sbtx_top_sbrx_sbinit_driver)

  sbtx_top_sbrx_sbinit_sequence_item seq_item;
  sbtx_top_sbrx_sbinit_drv_mon_cfg_obj cfg;

  function new(string name = "sbtx_top_sbrx_sbinit_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(sbtx_top_sbrx_sbinit_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_SBRX_SBINIT_DRV", "sbtx_top_sbrx_sbinit_drv_mon_cfg_obj not found in config_db for sbtx_top_sbrx_sbinit_driver")
    seq_item = sbtx_top_sbrx_sbinit_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.sbtx_top_vif.drv_cb);
      cfg.sbtx_top_vif.drv_cb.SB_RST_n <= seq_item.SB_RST_n;
      cfg.sbtx_top_vif.drv_cb.Pattern_Detected <= seq_item.Pattern_Detected;

      seq_item_port.item_done();
    end
  endtask
endclass

`endif // SBTX_TOP_SBRX_SBINIT_DRIVER_SVH
