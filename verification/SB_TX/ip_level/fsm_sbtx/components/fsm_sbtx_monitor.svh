`ifndef FSM_SBTX_MONITOR_SVH
`define FSM_SBTX_MONITOR_SVH

class fsm_sbtx_monitor extends uvm_monitor;
  `uvm_component_utils(fsm_sbtx_monitor)

  fsm_sbtx_sequence_item seq_item;
  fsm_sbtx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(fsm_sbtx_sequence_item, fsm_sbtx_monitor) mon_aimp;
  uvm_analysis_port#(fsm_sbtx_sequence_item) mon_aport;

  function new(string name = "fsm_sbtx_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(fsm_sbtx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FSM_SBTX_MON", "fsm_sbtx_drv_mon_cfg_obj not found in config_db for fsm_sbtx_monitor")
    if (cfg.fsm_sbtx_vif == null)
      `uvm_fatal("FSM_SBTX_MON", "fsm_sbtx_vif is null in drv_mon_cfg")
    mon_aport = new("mon_aport", this);
    mon_aimp  = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Retained for sequencer analysis port compatibility (all 18 pins are sampled live from mon_cb)
  function void write(fsm_sbtx_sequence_item t);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(cfg.fsm_sbtx_vif.mon_cb);
      seq_item = fsm_sbtx_sequence_item::type_id::create("seq_item");

      // Sample all 11 DUT inputs atomically at #1step before posedge CLK
      seq_item.RST_n           = cfg.fsm_sbtx_vif.mon_cb.RST_n;
      seq_item.OPCODE          = cfg.fsm_sbtx_vif.mon_cb.OPCODE;
      seq_item.Empty_Flag      = cfg.fsm_sbtx_vif.mon_cb.Empty_Flag;
      seq_item.Patt_Recev      = cfg.fsm_sbtx_vif.mon_cb.Patt_Recev;
      seq_item.Send_Pattern    = cfg.fsm_sbtx_vif.mon_cb.Send_Pattern;
      seq_item.Data_Marker_Out = cfg.fsm_sbtx_vif.mon_cb.Data_Marker_Out;
      seq_item.alarm_64        = cfg.fsm_sbtx_vif.mon_cb.alarm_64;
      seq_item.alarm_32        = cfg.fsm_sbtx_vif.mon_cb.alarm_32;
      seq_item.alarm_1ms       = cfg.fsm_sbtx_vif.mon_cb.alarm_1ms;
      seq_item.patt_alarm      = cfg.fsm_sbtx_vif.mon_cb.patt_alarm;

      // Sample FIFO write pins if fifo_bfm_vif is attached
      if (cfg.fifo_bfm_vif != null) begin
        seq_item.fifo_wr        = cfg.fifo_bfm_vif.mon_cb.fifo_wr;
        seq_item.data_marker_in = cfg.fifo_bfm_vif.mon_cb.data_marker_in;
      end else begin
        seq_item.fifo_wr        = 1'b0;
        seq_item.data_marker_in = 1'b0;
      end

      // Sample all 7 DUT outputs atomically at #1step before posedge CLK
      seq_item.Start_1ms       = cfg.fsm_sbtx_vif.mon_cb.Start_1ms;
      seq_item.Ser_En          = cfg.fsm_sbtx_vif.mon_cb.Ser_En;
      seq_item.Patt_Gen_En     = cfg.fsm_sbtx_vif.mon_cb.Patt_Gen_En;
      seq_item.FIFO_RD         = cfg.fsm_sbtx_vif.mon_cb.FIFO_RD;
      seq_item.Patt_Cycle_Done = cfg.fsm_sbtx_vif.mon_cb.Patt_Cycle_Done;
      seq_item.Out_Reset_Mess  = cfg.fsm_sbtx_vif.mon_cb.Out_Reset_Mess;
      seq_item.Ser_Done        = cfg.fsm_sbtx_vif.mon_cb.Ser_Done;

      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // FSM_SBTX_MONITOR_SVH
