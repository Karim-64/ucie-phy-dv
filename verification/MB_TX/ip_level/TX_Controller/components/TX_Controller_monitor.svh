`ifndef TX_CONTROLLER_MONITOR_SVH
`define TX_CONTROLLER_MONITOR_SVH

class TX_Controller_monitor extends uvm_monitor;
  `uvm_component_utils(TX_Controller_monitor)

  TX_Controller_mon_sequence_item seq_item;
  TX_Controller_mon_sequence_item seqr_item;
  TX_Controller_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(TX_Controller_driver_sequence_item, TX_Controller_monitor) mon_aimp;
  uvm_analysis_port#(TX_Controller_mon_sequence_item) mon_aport;

  function new(string name = "TX_Controller_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(TX_Controller_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("TX_CONTROLLER_MON", "TX_Controller_cfg_obj not found in config_db for TX_Controller_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(TX_Controller_driver_sequence_item t);
    seqr_item = TX_Controller_mon_sequence_item::type_id::create("seqr_item");
    seqr_item.Opcode_Synch = t.Opcode_Synch;
    seqr_item.RST_n = t.RST_n;
    seqr_item.Start_LTSM_Synch = t.Start_LTSM_Synch;
    seqr_item.EMPTY = t.EMPTY;
    seqr_item.EMPTY_2 = t.EMPTY_2;
    seqr_item.width_degrade_LTSM_Synch = t.width_degrade_LTSM_Synch;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = TX_Controller_mon_sequence_item::type_id::create("seq_item");
      @(cfg.TX_Controller_vif.mon_cb);
      if (seqr_item) begin
        seq_item.Opcode_Synch <= seqr_item.Opcode_Synch;
        seq_item.RST_n <= seqr_item.RST_n;
        seq_item.Start_LTSM_Synch <= seqr_item.Start_LTSM_Synch;
        seq_item.EMPTY <= seqr_item.EMPTY;
        seq_item.EMPTY_2 <= seqr_item.EMPTY_2;
        seq_item.width_degrade_LTSM_Synch <= seqr_item.width_degrade_LTSM_Synch;
      end
      seq_item.VALTRAIN_EN <= cfg.TX_Controller_vif.mon_cb.VALTRAIN_EN;
      seq_item.BYTE_MAP_EN <= cfg.TX_Controller_vif.mon_cb.BYTE_MAP_EN;
      seq_item.PerLaneID_EN <= cfg.TX_Controller_vif.mon_cb.PerLaneID_EN;
      seq_item.PN_EN <= cfg.TX_Controller_vif.mon_cb.PN_EN;
      seq_item.Scramble_EN <= cfg.TX_Controller_vif.mon_cb.Scramble_EN;
      seq_item.SEL_1 <= cfg.TX_Controller_vif.mon_cb.SEL_1;
      seq_item.SEL_2 <= cfg.TX_Controller_vif.mon_cb.SEL_2;
      seq_item.SEL_5 <= cfg.TX_Controller_vif.mon_cb.SEL_5;
      seq_item.End_LTSM <= cfg.TX_Controller_vif.mon_cb.End_LTSM;
      seq_item.RD_EN <= cfg.TX_Controller_vif.mon_cb.RD_EN;
      seq_item.RD_EN_2 <= cfg.TX_Controller_vif.mon_cb.RD_EN_2;


      seq_item.Done_1 <= cfg.VALTRAIN_Generator_bfm_vif.monitor_cb.Done_1;
      seq_item.Done_2 <= cfg.Byte_Mapper_bfm_vif.monitor_cb.done_2;
      seq_item.Done_3 <= cfg.PerLaneID_Generator_bfm_vif.monitor_cb.done_3;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // TX_CONTROLLER_MONITOR_SVH
