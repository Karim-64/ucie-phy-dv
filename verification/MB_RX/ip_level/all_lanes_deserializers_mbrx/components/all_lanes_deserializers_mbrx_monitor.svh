`ifndef ALL_LANES_DESERIALIZERS_MBRX_MONITOR_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_MONITOR_SVH

class all_lanes_deserializers_mbrx_monitor extends uvm_monitor;
  `uvm_component_utils(all_lanes_deserializers_mbrx_monitor)

  all_lanes_deserializers_mbrx_sequence_item seq_item;
  all_lanes_deserializers_mbrx_sequence_item seqr_item;
  all_lanes_deserializers_mbrx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(all_lanes_deserializers_mbrx_sequence_item, all_lanes_deserializers_mbrx_monitor) mon_aimp;
  uvm_analysis_port#(all_lanes_deserializers_mbrx_sequence_item) mon_aport;

  function new(string name = "all_lanes_deserializers_mbrx_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(all_lanes_deserializers_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_DESERIALIZERS_MBRX_MON", "all_lanes_deserializers_mbrx_cfg_obj not found in config_db for all_lanes_deserializers_mbrx_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(all_lanes_deserializers_mbrx_sequence_item t);
    seqr_item = all_lanes_deserializers_mbrx_sequence_item::type_id::create("seqr_item");
    seqr_item.RST_n = t.RST_n;
    seqr_item.Deserializer_EN1 = t.Deserializer_EN1;
    seqr_item.Deserializer_EN2 = t.Deserializer_EN2;
    seqr_item.Data_Lanes = t.Data_Lanes;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = all_lanes_deserializers_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.all_lanes_deserializers_mbrx_vif.mon_cb);
      if (seqr_item) begin
        seq_item.RST_n <= seqr_item.RST_n;
        seq_item.Deserializer_EN1 <= seqr_item.Deserializer_EN1;
        seq_item.Deserializer_EN2 <= seqr_item.Deserializer_EN2;
        seq_item.Data_Lanes <= seqr_item.Data_Lanes;
      end
      seq_item.All_Lanes <= cfg.all_lanes_deserializers_mbrx_vif.mon_cb.All_Lanes;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ALL_LANES_DESERIALIZERS_MBRX_MONITOR_SVH
