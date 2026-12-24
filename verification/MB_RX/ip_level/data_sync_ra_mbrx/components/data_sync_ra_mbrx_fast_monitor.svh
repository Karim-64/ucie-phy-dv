`ifndef DATA_SYNC_RA_MBRX_FAST_MONITOR_SVH
`define DATA_SYNC_RA_MBRX_FAST_MONITOR_SVH

class data_sync_ra_mbrx_fast_monitor extends uvm_monitor;
  `uvm_component_utils(data_sync_ra_mbrx_fast_monitor)

  data_sync_ra_mbrx_sequence_item seq_item;
  data_sync_ra_mbrx_sequence_item seqr_item;
  data_sync_ra_mbrx_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(data_sync_ra_mbrx_sequence_item, data_sync_ra_mbrx_fast_monitor) mon_aimp;
  uvm_analysis_port#(data_sync_ra_mbrx_sequence_item) mon_aport;

  function new(string name = "data_sync_ra_mbrx_fast_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(data_sync_ra_mbrx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DATA_SYNC_RA_MBRX_MON", "data_sync_ra_mbrx_cfg_obj not found in config_db for data_sync_ra_mbrx_fast_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(data_sync_ra_mbrx_sequence_item t);
    seqr_item = data_sync_ra_mbrx_sequence_item::type_id::create("seqr_item");
    seqr_item.fast_reset = t.fast_reset;
    seqr_item.Req_Src = t.Req_Src;
    seqr_item.fast_data = t.fast_data;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = data_sync_ra_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.data_sync_ra_mbrx_vif.fast_mon_cb);
      if (seqr_item) begin
        seq_item.fast_reset <= seqr_item.fast_reset;
        seq_item.Req_Src <= seqr_item.Req_Src;
        seq_item.fast_data <= seqr_item.fast_data;
      end
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // DATA_SYNC_RA_MBRX_FAST_MONITOR_SVH
