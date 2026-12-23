`ifndef DECODER_SBTX_CONTROL_DRIVER_SVH
`define DECODER_SBTX_CONTROL_DRIVER_SVH

class Decoder_SBTX_control_driver extends uvm_driver #(Decoder_SBTX_control_sequence_item);
  `uvm_component_utils(Decoder_SBTX_control_driver)

  Decoder_SBTX_control_sequence_item seq_item;
  Decoder_SBTX_control_drv_mon_cfg_obj cfg;

  function new(string name = "Decoder_SBTX_control_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Decoder_SBTX_control_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_CONTROL_DRV", "Decoder_SBTX_control_drv_mon_cfg_obj not found in config_db for Decoder_SBTX_control_driver")
    seq_item = Decoder_SBTX_control_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      cfg.Decoder_SBTX_vif.drv_cb.rst_n <= seq_item.rst_n;
      cfg.Decoder_SBTX_vif.drv_cb.state <= seq_item.state;
      cfg.Decoder_SBTX_vif.drv_cb.progress_stop <= seq_item.progress_stop;
      
      @(cfg.Decoder_SBTX_vif.drv_cb);
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // DECODER_SBTX_CONTROL_DRIVER_SVH
