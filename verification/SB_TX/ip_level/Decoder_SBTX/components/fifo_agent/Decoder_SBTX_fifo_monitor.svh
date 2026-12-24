`ifndef DECODER_SBTX_FIFO_MONITOR_SVH
`define DECODER_SBTX_FIFO_MONITOR_SVH

class Decoder_SBTX_fifo_monitor extends uvm_monitor;
  `uvm_component_utils(Decoder_SBTX_fifo_monitor)

  Decoder_SBTX_fifo_sequence_item seq_item;
  Decoder_SBTX_fifo_sequence_item seqr_item;
  Decoder_SBTX_fifo_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(Decoder_SBTX_fifo_sequence_item, Decoder_SBTX_fifo_monitor) mon_aimp;
  uvm_analysis_port#(Decoder_SBTX_fifo_sequence_item) mon_aport;

  event sample_done;

  function new(string name = "Decoder_SBTX_fifo_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Decoder_SBTX_fifo_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_FIFO_MON", "Decoder_SBTX_fifo_drv_mon_cfg_obj not found in config_db for Decoder_SBTX_fifo_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(Decoder_SBTX_fifo_sequence_item t);
    Decoder_SBTX_fifo_sequence_item tmp = Decoder_SBTX_fifo_sequence_item::type_id::create("seqr_item");
    tmp.empty_flag = t.empty_flag;
    tmp.interface_message = t.interface_message;
    tmp.data_marker_out = t.data_marker_out;
    tmp.reg_acc_marker_out = t.reg_acc_marker_out;
    tmp.reg_acc_data_marker_out = t.reg_acc_data_marker_out;
    tmp.comp_marker_out = t.comp_marker_out;
    tmp.rd_ack = t.rd_ack;
    seqr_item <= tmp;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Decoder_SBTX_fifo_sequence_item::type_id::create("seq_item");
      @(cfg.Decoder_SBTX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.empty_flag <= seqr_item.empty_flag;
        seq_item.interface_message <= seqr_item.interface_message;
        seq_item.data_marker_out <= seqr_item.data_marker_out;
        seq_item.reg_acc_marker_out <= seqr_item.reg_acc_marker_out;
        seq_item.reg_acc_data_marker_out <= seqr_item.reg_acc_data_marker_out;
        seq_item.comp_marker_out <= seqr_item.comp_marker_out;
        seq_item.rd_ack <= seqr_item.rd_ack;
      end
      else begin
        // no stimulus published yet (or agent configured passive): sample the bus
        seq_item.empty_flag <= cfg.Decoder_SBTX_vif.mon_cb.empty_flag;
        seq_item.interface_message <= cfg.Decoder_SBTX_vif.mon_cb.interface_message;
        seq_item.data_marker_out <= cfg.Decoder_SBTX_vif.mon_cb.data_marker_out;
        seq_item.reg_acc_marker_out <= cfg.Decoder_SBTX_vif.mon_cb.reg_acc_marker_out;
        seq_item.reg_acc_data_marker_out <= cfg.Decoder_SBTX_vif.mon_cb.reg_acc_data_marker_out;
        seq_item.comp_marker_out <= cfg.Decoder_SBTX_vif.mon_cb.comp_marker_out;
        seq_item.rd_ack <= cfg.Decoder_SBTX_vif.mon_cb.rd_ack;
      end
      seq_item.rd_en <= cfg.Decoder_SBTX_vif.mon_cb.rd_en;
      // #1step
      ->> sample_done;
      @(sample_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // DECODER_SBTX_FIFO_MONITOR_SVH
