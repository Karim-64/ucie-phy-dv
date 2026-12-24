`ifndef FSM_SBTX_MONITOR_SVH
`define FSM_SBTX_MONITOR_SVH

class fsm_sbtx_monitor extends uvm_monitor;
  `uvm_component_utils(fsm_sbtx_monitor)

  fsm_sbtx_sequence_item seq_item;
  fsm_sbtx_sequence_item seqr_item;
  fsm_sbtx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(fsm_sbtx_sequence_item, fsm_sbtx_monitor) mon_aimp;
  uvm_analysis_port#(fsm_sbtx_sequence_item) mon_aport;

  function new(string name = "fsm_sbtx_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(fsm_sbtx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FSM_SBTX_MON", "fsm_sbtx_cfg_obj not found in config_db for fsm_sbtx_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(fsm_sbtx_sequence_item t);
    seqr_item = fsm_sbtx_sequence_item::type_id::create("seqr_item");
    seqr_item.RST_n          = t.RST_n;
    seqr_item.OPCODE         = t.OPCODE;
    seqr_item.Patt_Recev     = t.Patt_Recev;
    seqr_item.Send_Pattern   = t.Send_Pattern;
    seqr_item.fifo_wr        = t.fifo_wr;
    seqr_item.data_marker_in = t.data_marker_in;
  endfunction

  task run_phase(uvm_phase phase);
    event nba_done;
    super.run_phase(phase);
    forever begin
      seq_item = fsm_sbtx_sequence_item::type_id::create("seq_item");
      @(cfg.fsm_sbtx_vif.mon_cb);
      if (seqr_item) begin
        seq_item.RST_n          <= seqr_item.RST_n;
        seq_item.OPCODE         <= seqr_item.OPCODE;
        seq_item.Patt_Recev     <= seqr_item.Patt_Recev;
        seq_item.Send_Pattern   <= seqr_item.Send_Pattern;
        seq_item.fifo_wr        <= seqr_item.fifo_wr;
        seq_item.data_marker_in <= seqr_item.data_marker_in;
      end
      else begin
        // Passive mode: sample DUT inputs directly from mon_cb
        seq_item.RST_n          <= cfg.fsm_sbtx_vif.mon_cb.RST_n;
        seq_item.OPCODE         <= cfg.fsm_sbtx_vif.mon_cb.OPCODE;
        seq_item.Patt_Recev     <= cfg.fsm_sbtx_vif.mon_cb.Patt_Recev;
        seq_item.Send_Pattern   <= cfg.fsm_sbtx_vif.mon_cb.Send_Pattern;
      end
      // BFM-driven DUT inputs
      seq_item.Empty_Flag      <= cfg.fsm_sbtx_vif.mon_cb.Empty_Flag;
      seq_item.Data_Marker_Out <= cfg.fsm_sbtx_vif.mon_cb.Data_Marker_Out;
      seq_item.alarm_64        <= cfg.fsm_sbtx_vif.mon_cb.alarm_64;
      seq_item.alarm_32        <= cfg.fsm_sbtx_vif.mon_cb.alarm_32;
      seq_item.alarm_1ms       <= cfg.fsm_sbtx_vif.mon_cb.alarm_1ms;
      seq_item.patt_alarm      <= cfg.fsm_sbtx_vif.mon_cb.patt_alarm;

      // DUT outputs
      seq_item.Start_1ms       <= cfg.fsm_sbtx_vif.mon_cb.Start_1ms;
      seq_item.Ser_En          <= cfg.fsm_sbtx_vif.mon_cb.Ser_En;
      seq_item.Patt_Gen_En     <= cfg.fsm_sbtx_vif.mon_cb.Patt_Gen_En;
      seq_item.FIFO_RD         <= cfg.fsm_sbtx_vif.mon_cb.FIFO_RD;
      seq_item.Patt_Cycle_Done <= cfg.fsm_sbtx_vif.mon_cb.Patt_Cycle_Done;
      seq_item.Out_Reset_Mess  <= cfg.fsm_sbtx_vif.mon_cb.Out_Reset_Mess;
      seq_item.Ser_Done        <= cfg.fsm_sbtx_vif.mon_cb.Ser_Done;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // FSM_SBTX_MONITOR_SVH
