`ifndef TIMER_MBRX_MONITOR_SVH
`define TIMER_MBRX_MONITOR_SVH

class Timer_MBRX_monitor extends uvm_monitor;
  `uvm_component_utils(Timer_MBRX_monitor)

  Timer_MBRX_sequence_item seq_item;
  Timer_MBRX_sequence_item seqr_item;
  Timer_MBRX_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(Timer_MBRX_sequence_item, Timer_MBRX_monitor) mon_aimp;
  uvm_analysis_port#(Timer_MBRX_sequence_item) mon_aport;

  function new(string name = "Timer_MBRX_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Timer_MBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TIMER_MBRX_MON", "Timer_MBRX_cfg_obj not found in config_db for Timer_MBRX_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(Timer_MBRX_sequence_item t);
    seqr_item = Timer_MBRX_sequence_item::type_id::create("seqr_item");
    seqr_item.rst_n = t.rst_n;
    seqr_item.start = t.start;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Timer_MBRX_sequence_item::type_id::create("seq_item");
      @(cfg.Timer_MBRX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.rst_n <= seqr_item.rst_n;
        seq_item.start <= seqr_item.start;
      end
      else begin
        seq_item.rst_n <= cfg.Timer_MBRX_vif.mon_cb.rst_n;
        seq_item.start <= cfg.Timer_MBRX_vif.mon_cb.start;
      end
      seq_item.alarm <= cfg.Timer_MBRX_vif.mon_cb.alarm;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // TIMER_MBRX_MONITOR_SVH
