`ifndef PER_LANE_MBRX_MONITOR_SVH
`define PER_LANE_MBRX_MONITOR_SVH

class per_lane_mbrx_monitor extends uvm_monitor;
  `uvm_component_utils(per_lane_mbrx_monitor)

  per_lane_mbrx_sequence_item seq_item;
  per_lane_mbrx_sequence_item seqr_item;
  per_lane_mbrx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(per_lane_mbrx_sequence_item, per_lane_mbrx_monitor) mon_aimp;
  uvm_analysis_port#(per_lane_mbrx_sequence_item) mon_aport;

  function new(string name = "per_lane_mbrx_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(per_lane_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PER_LANE_MBRX_MON", "per_lane_mbrx_cfg_obj not found in config_db for per_lane_mbrx_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(per_lane_mbrx_sequence_item t);
    seqr_item = per_lane_mbrx_sequence_item::type_id::create("seqr_item");
    seqr_item.RST_n = t.RST_n;
    seqr_item.Width_Degrade_Update = t.Width_Degrade_Update;
    seqr_item.Width_Degrade = t.Width_Degrade;
    seqr_item.LTSM_State = t.LTSM_State;
    seqr_item.Lanes_IDs = t.Lanes_IDs;
    seqr_item.LFSR_Pattern = t.LFSR_Pattern;
    seqr_item.Compare_ip = t.Compare_ip;
    seqr_item.Error_Threshold = t.Error_Threshold;
    seqr_item.Comparison_Type = t.Comparison_Type;
    seqr_item.Comparison_EN = t.Comparison_EN;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = per_lane_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.per_lane_mbrx_vif.mon_cb);
      if (seqr_item) begin
        seq_item.RST_n <= seqr_item.RST_n;
        seq_item.Width_Degrade_Update <= seqr_item.Width_Degrade_Update;
        seq_item.Width_Degrade <= seqr_item.Width_Degrade;
        seq_item.LTSM_State <= seqr_item.LTSM_State;
        seq_item.Lanes_IDs <= seqr_item.Lanes_IDs;
        seq_item.LFSR_Pattern <= seqr_item.LFSR_Pattern;
        seq_item.Compare_ip <= seqr_item.Compare_ip;
        seq_item.Error_Threshold <= seqr_item.Error_Threshold;
        seq_item.Comparison_Type <= seqr_item.Comparison_Type;
        seq_item.Comparison_EN <= seqr_item.Comparison_EN;
      end
      seq_item.Comparison_Done <= cfg.per_lane_mbrx_vif.mon_cb.Comparison_Done;
      seq_item.Faulty_Lanes <= cfg.per_lane_mbrx_vif.mon_cb.Faulty_Lanes;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // PER_LANE_MBRX_MONITOR_SVH
