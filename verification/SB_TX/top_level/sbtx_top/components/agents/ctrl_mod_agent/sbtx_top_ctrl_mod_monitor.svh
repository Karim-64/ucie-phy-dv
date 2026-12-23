`ifndef SBTX_TOP_CTRL_MOD_MONITOR_SVH
`define SBTX_TOP_CTRL_MOD_MONITOR_SVH

class sbtx_top_ctrl_mod_monitor extends uvm_monitor;
  `uvm_component_utils(sbtx_top_ctrl_mod_monitor)

  sbtx_top_ctrl_mod_sequence_item seq_item;
  sbtx_top_ctrl_mod_sequence_item seqr_item;
  sbtx_top_ctrl_mod_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(sbtx_top_ctrl_mod_sequence_item, sbtx_top_ctrl_mod_monitor) mon_aimp;
  uvm_analysis_port#(sbtx_top_ctrl_mod_sequence_item) mon_aport;

  function new(string name = "sbtx_top_ctrl_mod_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(sbtx_top_ctrl_mod_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("SBTX_TOP_CTRL_MOD_MON", "sbtx_top_ctrl_mod_drv_mon_cfg_obj not found in config_db for sbtx_top_ctrl_mod_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(sbtx_top_ctrl_mod_sequence_item t);
    seqr_item = sbtx_top_ctrl_mod_sequence_item::type_id::create("seqr_item");
    seqr_item.RST_n = t.RST_n;
    seqr_item.State = t.State;
    seqr_item.Send_Pattern = t.Send_Pattern;
    seqr_item.Progress_Stop = t.Progress_Stop;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = sbtx_top_ctrl_mod_sequence_item::type_id::create("seq_item");
      @(cfg.sbtx_top_vif.mon_cb);
      if (seqr_item) begin
        seq_item.RST_n <= seqr_item.RST_n;
        seq_item.State <= seqr_item.State;
        seq_item.Send_Pattern <= seqr_item.Send_Pattern;
        seq_item.Progress_Stop <= seqr_item.Progress_Stop;
      end
      else begin
        // no stimulus published yet (or agent configured passive): sample the bus
        seq_item.RST_n <= cfg.sbtx_top_vif.mon_cb.RST_n;
        seq_item.State <= cfg.sbtx_top_vif.mon_cb.State;
        seq_item.Send_Pattern <= cfg.sbtx_top_vif.mon_cb.Send_Pattern;
        seq_item.Progress_Stop <= cfg.sbtx_top_vif.mon_cb.Progress_Stop;
      end
      seq_item.pl_cfg_crd <= cfg.sbtx_top_vif.mon_cb.pl_cfg_crd;
      seq_item.UIE <= cfg.sbtx_top_vif.mon_cb.UIE;
      seq_item.PHY_Resend_Req <= cfg.sbtx_top_vif.mon_cb.PHY_Resend_Req;
      seq_item.Pattern_Done_Synch <= cfg.sbtx_top_vif.mon_cb.Pattern_Done_Synch;
      seq_item.Ser_Done <= cfg.sbtx_top_vif.mon_cb.Ser_Done;
      seq_item.Comp_Vld <= cfg.sbtx_top_vif.mon_cb.Comp_Vld;
      seq_item.Completion_Message <= cfg.sbtx_top_vif.mon_cb.Completion_Message;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // SBTX_TOP_CTRL_MOD_MONITOR_SVH
