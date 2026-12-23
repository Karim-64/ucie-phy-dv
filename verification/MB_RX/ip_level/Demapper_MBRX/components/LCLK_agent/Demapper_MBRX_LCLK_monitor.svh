`ifndef DEMAPPER_MBRX_LCLK_MONITOR_SVH
`define DEMAPPER_MBRX_LCLK_MONITOR_SVH

class Demapper_MBRX_LCLK_monitor extends uvm_monitor;
  `uvm_component_utils(Demapper_MBRX_LCLK_monitor)

  Demapper_MBRX_LCLK_sequence_item seq_item;
  Demapper_MBRX_LCLK_sequence_item seqr_item;
  Demapper_MBRX_LCLK_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(Demapper_MBRX_LCLK_sequence_item, Demapper_MBRX_LCLK_monitor) mon_aimp;
  uvm_analysis_port#(Demapper_MBRX_LCLK_sequence_item) mon_aport;

  function new(string name = "Demapper_MBRX_LCLK_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Demapper_MBRX_LCLK_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_LCLK_MON", "Demapper_MBRX_LCLK_drv_mon_cfg_obj not found in config_db for Demapper_MBRX_LCLK_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(Demapper_MBRX_LCLK_sequence_item t);
    seqr_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("seqr_item");
    seqr_item.l_rst_n = t.l_rst_n;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("seq_item");
      @(cfg.Demapper_MBRX_vif.mon_cb);
      if (seqr_item)
        seq_item.l_rst_n <= seqr_item.l_rst_n;
      else
        seq_item.l_rst_n <= cfg.Demapper_MBRX_vif.mon_cb.l_rst_n;
      seq_item.mb_rx_done <= cfg.Demapper_MBRX_vif.mon_cb.mb_rx_done;
      seq_item.pl_data <= cfg.Demapper_MBRX_vif.mon_cb.pl_data;
      seq_item.pl_valid <= cfg.Demapper_MBRX_vif.mon_cb.pl_valid;
      seq_item.pl_error <= cfg.Demapper_MBRX_vif.mon_cb.pl_error;
      seq_item.o_empty <= cfg.Demapper_MBRX_vif.mon_cb.o_empty;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_LCLK_MONITOR_SVH
