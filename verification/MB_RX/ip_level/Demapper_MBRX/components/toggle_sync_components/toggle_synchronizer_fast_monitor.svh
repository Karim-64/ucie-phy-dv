`ifndef TOGGLE_SYNCHRONIZER_FAST_MONITOR_SVH
`define TOGGLE_SYNCHRONIZER_FAST_MONITOR_SVH

class toggle_synchronizer_fast_monitor extends uvm_monitor;
  `uvm_component_utils(toggle_synchronizer_fast_monitor)

  toggle_synchronizer_fast_sequence_item seq_item;
  toggle_synchronizer_fast_sequence_item seqr_item;
  toggle_synchronizer_fast_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(toggle_synchronizer_fast_sequence_item, toggle_synchronizer_fast_monitor) mon_aimp;
  uvm_analysis_port#(toggle_synchronizer_fast_sequence_item) mon_aport;

  function new(string name = "toggle_synchronizer_fast_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(toggle_synchronizer_fast_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TOGGLE_SYNCHRONIZER_fast_MON", "toggle_synchronizer_fast_cfg_obj not found in config_db for toggle_synchronizer_fast_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(toggle_synchronizer_fast_sequence_item t);
    seqr_item = toggle_synchronizer_fast_sequence_item::type_id::create("seqr_item");
    seqr_item.f_rst_n = t.f_rst_n;
    seqr_item.event_in = t.event_in;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = toggle_synchronizer_fast_sequence_item::type_id::create("seq_item");
      @(cfg.toggle_synchronizer_fast_vif.mon_cb);
      if (seqr_item) begin
        seq_item.f_rst_n <= seqr_item.f_rst_n;
        seq_item.event_in <= seqr_item.event_in;
      end
      else begin
        seq_item.f_rst_n <= cfg.toggle_synchronizer_fast_vif.mon_cb.f_rst_n;
        seq_item.event_in <= cfg.toggle_synchronizer_fast_vif.mon_cb.event_in;
      end
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // TOGGLE_SYNCHRONIZER_FAST_MONITOR_SVH
