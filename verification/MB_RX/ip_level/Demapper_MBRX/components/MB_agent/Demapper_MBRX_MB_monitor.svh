`ifndef DEMAPPER_MBRX_MB_MONITOR_SVH
`define DEMAPPER_MBRX_MB_MONITOR_SVH

class Demapper_MBRX_MB_monitor extends uvm_monitor;
  `uvm_component_utils(Demapper_MBRX_MB_monitor)

  Demapper_MBRX_MB_sequence_item seq_item;
  Demapper_MBRX_MB_sequence_item seqr_item;
  Demapper_MBRX_MB_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(Demapper_MBRX_MB_sequence_item, Demapper_MBRX_MB_monitor) mon_aimp;
  uvm_analysis_port#(Demapper_MBRX_MB_sequence_item) mon_aport;

  function new(string name = "Demapper_MBRX_MB_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Demapper_MBRX_MB_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_MB_MON", "Demapper_MBRX_MB_drv_mon_cfg_obj not found in config_db for Demapper_MBRX_MB_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(Demapper_MBRX_MB_sequence_item t);
    seqr_item = Demapper_MBRX_MB_sequence_item::type_id::create("seqr_item");
    seqr_item.r_rst_n = t.r_rst_n;
    seqr_item.ip_bytes = t.ip_bytes;
    seqr_item.valid_detected = t.valid_detected;
    seqr_item.width_degrade_update = t.width_degrade_update;
    seqr_item.width_degrade = t.width_degrade;
    seqr_item.valid_frame_err = t.valid_frame_err;
    seqr_item.dete_succ = t.dete_succ;
    seqr_item.deser_done = t.deser_done;
    seqr_item.ltsm_state = t.ltsm_state;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Demapper_MBRX_MB_sequence_item::type_id::create("seq_item");
      @(cfg.Demapper_MBRX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.r_rst_n <= seqr_item.r_rst_n;
        seq_item.ip_bytes <= seqr_item.ip_bytes;
        seq_item.valid_detected <= seqr_item.valid_detected;
        seq_item.width_degrade <= seqr_item.width_degrade;
        seq_item.width_degrade_update <= seqr_item.width_degrade_update;
        seq_item.valid_frame_err <= seqr_item.valid_frame_err;
        seq_item.dete_succ <= seqr_item.dete_succ;
        seq_item.deser_done <= seqr_item.deser_done;
        seq_item.ltsm_state <= seqr_item.ltsm_state;
      end
      else begin
        // no stimulus published yet (or agent configured passive): sample the bus
        seq_item.r_rst_n <= cfg.Demapper_MBRX_vif.mon_cb.r_rst_n;
        seq_item.ip_bytes <= cfg.Demapper_MBRX_vif.mon_cb.ip_bytes;
        seq_item.valid_detected <= cfg.Demapper_MBRX_vif.mon_cb.valid_detected;
        seq_item.width_degrade_update <= cfg.Demapper_MBRX_vif.mon_cb.width_degrade_update;
        seq_item.width_degrade <= cfg.Demapper_MBRX_vif.mon_cb.width_degrade;
        seq_item.valid_frame_err <= cfg.Demapper_MBRX_vif.mon_cb.valid_frame_err;
        seq_item.dete_succ <= cfg.Demapper_MBRX_vif.mon_cb.dete_succ;
        seq_item.deser_done <= cfg.Demapper_MBRX_vif.mon_cb.deser_done;
        seq_item.ltsm_state <= cfg.Demapper_MBRX_vif.mon_cb.ltsm_state;
      end
      seq_item.o_full <= cfg.Demapper_MBRX_vif.mon_cb.o_full;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_MONITOR_SVH
