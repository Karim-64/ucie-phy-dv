`ifndef SBTX_TOP_SB_SERIAL_MONITOR_SVH
`define SBTX_TOP_SB_SERIAL_MONITOR_SVH

class sbtx_top_sb_serial_monitor extends uvm_monitor;
  `uvm_component_utils(sbtx_top_sb_serial_monitor)

  sbtx_top_sb_serial_sequence_item seq_item;
  sbtx_top_sb_serial_drv_mon_cfg_obj cfg;
  uvm_analysis_port#(sbtx_top_sb_serial_sequence_item) mon_aport;

  function new(string name = "sbtx_top_sb_serial_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(sbtx_top_sb_serial_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_SB_SERIAL_MON", "sbtx_top_sb_serial_drv_mon_cfg_obj not found in config_db for sbtx_top_sb_serial_monitor")
    mon_aport = new("mon_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    event nba_done;
    super.run_phase(phase);
    forever begin
      seq_item = sbtx_top_sb_serial_sequence_item::type_id::create("seq_item");
      @(cfg.sbtx_top_vif.mon_cb);
      seq_item.SBTX_CLK <= cfg.sbtx_top_vif.mon_cb.SBTX_CLK;
      seq_item.SBTX_DATA <= cfg.sbtx_top_vif.mon_cb.SBTX_DATA;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // SBTX_TOP_SB_SERIAL_MONITOR_SVH
