`ifndef PERLANEID_GENERATOR_MONITOR_SVH
`define PERLANEID_GENERATOR_MONITOR_SVH

class PerLaneID_Generator_monitor extends uvm_monitor;
  `uvm_component_utils(PerLaneID_Generator_monitor)

  PerLaneID_Generator_sequence_item seq_item;
  PerLaneID_Generator_drv_mon_cfg_obj cfg;
  uvm_analysis_port#(PerLaneID_Generator_sequence_item) mon_aport;

  function new(string name = "PerLaneID_Generator_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(PerLaneID_Generator_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("PERLANEID_GENERATOR_MON", "PerLaneID_Generator_cfg_obj not found in config_db for PerLaneID_Generator_monitor")
    mon_aport = new("mon_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = PerLaneID_Generator_sequence_item::type_id::create("seq_item");
      @(cfg.PerLaneID_Generator_vif.mon_cb);
      seq_item.PerLaneID_EN = cfg.PerLaneID_Generator_vif.mon_cb.PerLaneID_EN;
      seq_item.width_degrade_LTSM_Synch = cfg.PerLaneID_Generator_vif.mon_cb.width_degrade_LTSM_Synch;
      seq_item.Lanes = cfg.PerLaneID_Generator_vif.mon_cb.Lanes;
      seq_item.Valid = cfg.PerLaneID_Generator_vif.mon_cb.Valid;
      seq_item.VLD_SER_EN = cfg.PerLaneID_Generator_vif.mon_cb.VLD_SER_EN;
      seq_item.LANE_SER_EN = cfg.PerLaneID_Generator_vif.mon_cb.LANE_SER_EN;
      seq_item.Done_3 = cfg.PerLaneID_Generator_vif.mon_cb.Done_3;
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // PERLANEID_GENERATOR_MONITOR_SVH
