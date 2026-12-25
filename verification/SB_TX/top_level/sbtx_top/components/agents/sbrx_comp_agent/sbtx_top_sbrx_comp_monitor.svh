`ifndef SBTX_TOP_SBRX_COMP_MONITOR_SVH
`define SBTX_TOP_SBRX_COMP_MONITOR_SVH

class sbtx_top_sbrx_comp_monitor extends uvm_monitor;
  `uvm_component_utils(sbtx_top_sbrx_comp_monitor)

  sbtx_top_sbrx_comp_sequence_item seq_item;
  sbtx_top_sbrx_comp_drv_mon_cfg_obj cfg;
  uvm_analysis_port#(sbtx_top_sbrx_comp_sequence_item) mon_aport;

  function new(string name = "sbtx_top_sbrx_comp_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(sbtx_top_sbrx_comp_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_SBRX_COMP_MON", "sbtx_top_sbrx_comp_drv_mon_cfg_obj not found in config_db for sbtx_top_sbrx_comp_monitor")
    mon_aport = new("mon_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    event nba_done;
    super.run_phase(phase);
    forever begin
      seq_item = sbtx_top_sbrx_comp_sequence_item::type_id::create("seq_item");
      @(cfg.sbtx_top_vif.mon_cb);
      seq_item.Comp_Vld <= cfg.sbtx_top_vif.mon_cb.Comp_Vld;
      seq_item.Completion_Message <= cfg.sbtx_top_vif.mon_cb.Completion_Message;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // SBTX_TOP_SBRX_COMP_MONITOR_SVH
