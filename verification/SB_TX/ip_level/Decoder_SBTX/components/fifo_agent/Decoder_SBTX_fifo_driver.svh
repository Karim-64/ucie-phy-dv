`ifndef DECODER_SBTX_FIFO_DRIVER_SVH
`define DECODER_SBTX_FIFO_DRIVER_SVH

class Decoder_SBTX_fifo_driver extends uvm_driver #(Decoder_SBTX_fifo_sequence_item);
  `uvm_component_utils(Decoder_SBTX_fifo_driver)

  Decoder_SBTX_fifo_sequence_item seq_item;
  Decoder_SBTX_fifo_drv_mon_cfg_obj cfg;

  // uvm_analysis_port#(Decoder_SBTX_fifo_sequence_item) drv_aport;

  function new(string name = "Decoder_SBTX_fifo_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Decoder_SBTX_fifo_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_FIFO_DRV", "Decoder_SBTX_fifo_drv_mon_cfg_obj not found in config_db for Decoder_SBTX_fifo_driver")
    seq_item = Decoder_SBTX_fifo_sequence_item::type_id::create("seq_item");

    // drv_aport = new("drv_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      cfg.Decoder_SBTX_vif.drv_cb.empty_flag <= seq_item.empty_flag;
      cfg.Decoder_SBTX_vif.drv_cb.interface_message <= seq_item.interface_message;
      cfg.Decoder_SBTX_vif.drv_cb.data_marker_out <= seq_item.data_marker_out;
      cfg.Decoder_SBTX_vif.drv_cb.reg_acc_marker_out <= seq_item.reg_acc_marker_out;
      cfg.Decoder_SBTX_vif.drv_cb.reg_acc_data_marker_out <= seq_item.reg_acc_data_marker_out;
      cfg.Decoder_SBTX_vif.drv_cb.comp_marker_out <= seq_item.comp_marker_out;
      cfg.Decoder_SBTX_vif.drv_cb.rd_ack <= seq_item.rd_ack;
            
      @(cfg.Decoder_SBTX_vif.drv_cb);
      seq_item_port.item_done();

      // seq_item.rd_en <= cfg.Decoder_SBTX_vif.drv_cb.rd_en;
      // drv_aport.write(seq_item);
    end
  endtask
endclass

`endif // DECODER_SBTX_FIFO_DRIVER_SVH
