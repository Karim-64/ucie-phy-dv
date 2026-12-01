`ifndef PRIORITYREGISTERBLOCK_SBRX_MONITOR_SVH
`define PRIORITYREGISTERBLOCK_SBRX_MONITOR_SVH

class PriorityRegisterBlock_SBRX_monitor extends uvm_monitor;
  `uvm_component_utils(PriorityRegisterBlock_SBRX_monitor)

  PriorityRegisterBlock_SBRX_sequence_item seq_item;
  PriorityRegisterBlock_SBRX_sequence_item seqr_item;
  PriorityRegisterBlock_SBRX_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(PriorityRegisterBlock_SBRX_sequence_item, PriorityRegisterBlock_SBRX_monitor) mon_aimp;
  uvm_analysis_port#(PriorityRegisterBlock_SBRX_sequence_item) mon_aport;

  function new(string name = "PriorityRegisterBlock_SBRX_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(PriorityRegisterBlock_SBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PRIORITYREGISTERBLOCK_SBRX_MON", "PriorityRegisterBlock_SBRX_cfg_obj not found in config_db for PriorityRegisterBlock_SBRX_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(PriorityRegisterBlock_SBRX_sequence_item t);
    seqr_item = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("seqr_item");
    seqr_item.sys_rst = t.sys_rst;
    seqr_item.completion_pkt_data = t.completion_pkt_data;
    seqr_item.sync_fifo_data = t.sync_fifo_data;
    seqr_item.request_pkt_data = t.request_pkt_data;
    seqr_item.completion_pkt_empty = t.completion_pkt_empty;
    seqr_item.sync_fifo_empty = t.sync_fifo_empty;
    seqr_item.request_pkt_empty = t.request_pkt_empty;
    seqr_item.active_flag = t.active_flag;
    seqr_item.avail_credit = t.avail_credit;
    seqr_item.lp_clk_ack = t.lp_clk_ack;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = PriorityRegisterBlock_SBRX_sequence_item::type_id::create("seq_item");
      @(cfg.PriorityRegisterBlock_SBRX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.sys_rst <= seqr_item.sys_rst;
        seq_item.completion_pkt_data <= seqr_item.completion_pkt_data;
        seq_item.sync_fifo_data <= seqr_item.sync_fifo_data;
        seq_item.request_pkt_data <= seqr_item.request_pkt_data;
        seq_item.completion_pkt_empty <= seqr_item.completion_pkt_empty;
        seq_item.sync_fifo_empty <= seqr_item.sync_fifo_empty;
        seq_item.request_pkt_empty <= seqr_item.request_pkt_empty;
        seq_item.active_flag <= seqr_item.active_flag;
        seq_item.avail_credit <= seqr_item.avail_credit;
        seq_item.lp_clk_ack <= seqr_item.lp_clk_ack;
      end
      seq_item.pl_cfg <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.pl_cfg;
      seq_item.pl_cfg_vld <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.pl_cfg_vld;
      seq_item.completion_rd_en <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.completion_rd_en;
      seq_item.sync_rd_en <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.sync_rd_en;
      seq_item.request_rd_en <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.request_rd_en;
      seq_item.credit_decr <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.credit_decr;
      seq_item.clk_hs_start <= cfg.PriorityRegisterBlock_SBRX_vif.mon_cb.clk_hs_start;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // PRIORITYREGISTERBLOCK_SBRX_MONITOR_SVH
