`ifndef BYTE_MAPPER_MONITOR_SVH
`define BYTE_MAPPER_MONITOR_SVH

class Byte_Mapper_monitor extends uvm_monitor;
  `uvm_component_utils(Byte_Mapper_monitor)

  Byte_Mapper_sequence_item seq_item;
  Byte_Mapper_sequence_item seqr_item;
  Byte_Mapper_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(Byte_Mapper_sequence_item, Byte_Mapper_monitor) mon_aimp;
  uvm_analysis_port#(Byte_Mapper_sequence_item) mon_aport;

  function new(string name = "Byte_Mapper_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Byte_Mapper_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("BYTE_MAPPER_MON", "Byte_Mapper_cfg_obj not found in config_db for Byte_Mapper_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(Byte_Mapper_sequence_item t);
    seqr_item = Byte_Mapper_sequence_item::type_id::create("seqr_item");
    seqr_item.BYTE_MAP_EN = t.BYTE_MAP_EN;
    seqr_item.width_degrade_LTSM_Synch = t.width_degrade_LTSM_Synch;
    seqr_item.lp_data_Synch = t.lp_data_Synch;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Byte_Mapper_sequence_item::type_id::create("seq_item");
      @(cfg.Byte_Mapper_vif.mon_cb);
      if (seqr_item) begin
        seq_item.BYTE_MAP_EN <= seqr_item.BYTE_MAP_EN;
        seq_item.width_degrade_LTSM_Synch <= seqr_item.width_degrade_LTSM_Synch;
        seq_item.lp_data_Synch <= seqr_item.lp_data_Synch;
      end
      seq_item.Lanes <= cfg.Byte_Mapper_vif.mon_cb.Lanes;
      seq_item.Valid <= cfg.Byte_Mapper_vif.mon_cb.Valid;
      seq_item.VLD_SER_EN <= cfg.Byte_Mapper_vif.mon_cb.VLD_SER_EN;
      seq_item.LANE_SER_EN <= cfg.Byte_Mapper_vif.mon_cb.LANE_SER_EN;
      seq_item.Done_2 <= cfg.Byte_Mapper_vif.mon_cb.Done_2;
      #1step mon_aport.write(seq_item);
      // $display("%sTime = %t%s", `COLOR_YELLOW, $time, `COLOR_RESET);
      // $display("%sMONITOR Lanes%s", `COLOR_YELLOW, `COLOR_RESET);
      // foreach(seq_item.Lanes[i])
      //   $write("%s Lanes[%0d] = %h %s",`COLOR_YELLOW, i, seq_item.Lanes[i], `COLOR_RESET);
      // $display("\n");
    end
  endtask
endclass

`endif // BYTE_MAPPER_MONITOR_SVH
