`ifndef FIFO_SBTX_MONITOR_SVH
`define FIFO_SBTX_MONITOR_SVH

class FIFO_SBTX_monitor extends uvm_monitor;
  `uvm_component_utils(FIFO_SBTX_monitor)

  FIFO_SBTX_sequence_item seq_item;
  FIFO_SBTX_sequence_item seqr_item;
  FIFO_SBTX_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(FIFO_SBTX_sequence_item, FIFO_SBTX_monitor) mon_aimp;
  uvm_analysis_port#(FIFO_SBTX_sequence_item) mon_aport;

  function new(string name = "FIFO_SBTX_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(FIFO_SBTX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FIFO_SBTX_MON", "FIFO_SBTX_cfg_obj not found in config_db for FIFO_SBTX_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(FIFO_SBTX_sequence_item t);
    seqr_item = FIFO_SBTX_sequence_item::type_id::create("seqr_item");
    seqr_item.rst_n = t.rst_n;
    seqr_item.wr_en = t.wr_en;
    seqr_item.rd_en = t.rd_en;
    seqr_item.data_in = t.data_in;
    seqr_item.data_marker = t.data_marker;
    seqr_item.reg_acc_marker = t.reg_acc_marker;
    seqr_item.reg_acc_data_marker = t.reg_acc_data_marker;
    seqr_item.comp_marker = t.comp_marker;
    seqr_item.req_resp_marker = t.req_resp_marker;
  endfunction

  task run_phase(uvm_phase phase);
    event nba_done;
    super.run_phase(phase);
    forever begin
      seq_item = FIFO_SBTX_sequence_item::type_id::create("seq_item");
      @(cfg.FIFO_SBTX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.rst_n <= seqr_item.rst_n;
        seq_item.wr_en <= seqr_item.wr_en;
        seq_item.rd_en <= seqr_item.rd_en;
        seq_item.data_in <= seqr_item.data_in;
        seq_item.data_marker <= seqr_item.data_marker;
        seq_item.reg_acc_marker <= seqr_item.reg_acc_marker;
        seq_item.reg_acc_data_marker <= seqr_item.reg_acc_data_marker;
        seq_item.comp_marker <= seqr_item.comp_marker;
        seq_item.req_resp_marker <= seqr_item.req_resp_marker;
      end
      seq_item.data_out <= cfg.FIFO_SBTX_vif.mon_cb.data_out;
      seq_item.data_marker_out <= cfg.FIFO_SBTX_vif.mon_cb.data_marker_out;
      seq_item.reg_acc_marker_out <= cfg.FIFO_SBTX_vif.mon_cb.reg_acc_marker_out;
      seq_item.reg_acc_data_marker_out <= cfg.FIFO_SBTX_vif.mon_cb.reg_acc_data_marker_out;
      seq_item.comp_marker_out <= cfg.FIFO_SBTX_vif.mon_cb.comp_marker_out;
      seq_item.empty <= cfg.FIFO_SBTX_vif.mon_cb.empty;
      seq_item.rd_ack <= cfg.FIFO_SBTX_vif.mon_cb.rd_ack;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // FIFO_SBTX_MONITOR_SVH
