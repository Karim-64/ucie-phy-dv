`ifndef DECODER_SBTX_UIRB_DRIVER_SVH
`define DECODER_SBTX_UIRB_DRIVER_SVH

class Decoder_SBTX_uirb_driver extends uvm_driver #(Decoder_SBTX_uirb_sequence_item);
  `uvm_component_utils(Decoder_SBTX_uirb_driver)

  Decoder_SBTX_uirb_sequence_item seq_item;
  Decoder_SBTX_uirb_drv_mon_cfg_obj cfg;

  function new(string name = "Decoder_SBTX_uirb_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Decoder_SBTX_uirb_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_UIRB_DRV", "Decoder_SBTX_uirb_drv_mon_cfg_obj not found in config_db for Decoder_SBTX_uirb_driver")
    seq_item = Decoder_SBTX_uirb_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      cfg.Decoder_SBTX_vif.drv_cb.uirb_done <= seq_item.uirb_done;
      cfg.Decoder_SBTX_vif.drv_cb.uirb_resp <= seq_item.uirb_resp;
      
      @(cfg.Decoder_SBTX_vif.drv_cb);
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // DECODER_SBTX_UIRB_DRIVER_SVH
