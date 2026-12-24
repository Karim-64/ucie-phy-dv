`ifndef SBTX_TOP_SBRX_SBINIT_MONITOR_SVH
`define SBTX_TOP_SBRX_SBINIT_MONITOR_SVH

class sbtx_top_sbrx_sbinit_monitor extends uvm_monitor;
  `uvm_component_utils(sbtx_top_sbrx_sbinit_monitor)

  sbtx_top_sbrx_sbinit_sequence_item seq_item;
  sbtx_top_sbrx_sbinit_sequence_item seqr_item;
  sbtx_top_sbrx_sbinit_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(sbtx_top_sbrx_sbinit_sequence_item, sbtx_top_sbrx_sbinit_monitor) mon_aimp;
  uvm_analysis_port#(sbtx_top_sbrx_sbinit_sequence_item) mon_aport;

  function new(string name = "sbtx_top_sbrx_sbinit_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(sbtx_top_sbrx_sbinit_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_SBRX_SBINIT_MON", "sbtx_top_sbrx_sbinit_drv_mon_cfg_obj not found in config_db for sbtx_top_sbrx_sbinit_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(sbtx_top_sbrx_sbinit_sequence_item t);
    sbtx_top_sbrx_sbinit_sequence_item tmp = sbtx_top_sbrx_sbinit_sequence_item::type_id::create("seqr_item");
    tmp.SB_RST_n = t.SB_RST_n;
    tmp.Pattern_Detected = t.Pattern_Detected;
    seqr_item <= tmp;
  endfunction

  task run_phase(uvm_phase phase);
    event nba_done;
    super.run_phase(phase);
    forever begin
      seq_item = sbtx_top_sbrx_sbinit_sequence_item::type_id::create("seq_item");
      @(cfg.sbtx_top_vif.mon_cb);
      if (seqr_item) begin
        seq_item.SB_RST_n <= seqr_item.SB_RST_n;
        seq_item.Pattern_Detected <= seqr_item.Pattern_Detected;
      end
      else begin
        // no stimulus published yet (or agent configured passive): sample the bus
        seq_item.SB_RST_n <= cfg.sbtx_top_vif.mon_cb.SB_RST_n;
        seq_item.Pattern_Detected <= cfg.sbtx_top_vif.mon_cb.Pattern_Detected;
      end
      seq_item.Pattern_Done <= cfg.sbtx_top_vif.mon_cb.Pattern_Done;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // SBTX_TOP_SBRX_SBINIT_MONITOR_SVH
