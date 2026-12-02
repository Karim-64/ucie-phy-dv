`ifndef VALID_CHECKER_MBRX_VC_MONITOR_SVH
`define VALID_CHECKER_MBRX_VC_MONITOR_SVH

class valid_checker_mbrx_VC_monitor extends uvm_monitor;
  `uvm_component_utils(valid_checker_mbrx_VC_monitor)

  valid_checker_mbrx_VC_sequence_item seq_item;
  valid_checker_mbrx_VC_sequence_item seqr_item;
  valid_checker_mbrx_VC_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(valid_checker_mbrx_VC_sequence_item, valid_checker_mbrx_VC_monitor) mon_aimp;
  uvm_analysis_port#(valid_checker_mbrx_VC_sequence_item) mon_aport;

  function new(string name = "valid_checker_mbrx_VC_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(valid_checker_mbrx_VC_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALID_CHECKER_MBRX_VC_MON", "valid_checker_mbrx_VC_drv_mon_cfg_obj not found in config_db for valid_checker_mbrx_VC_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  // Called by the sequences (through seqr_aport) with the item currently being driven
  function void write(valid_checker_mbrx_VC_sequence_item t);
    seqr_item = valid_checker_mbrx_VC_sequence_item::type_id::create("seqr_item");
    seqr_item.rst_n = t.rst_n;
    seqr_item.ltsm_state = t.ltsm_state;
    seqr_item.sampled_bit = t.sampled_bit;
    seqr_item.valid_en = t.valid_en;
    seqr_item.width_degrade_update = t.width_degrade_update;
    seqr_item.width_degrade = t.width_degrade;
    seqr_item.error_threshold = t.error_threshold;
    seqr_item.inject_error    = t.inject_error;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = valid_checker_mbrx_VC_sequence_item::type_id::create("seq_item");
      @(cfg.valid_checker_mbrx_vif.mon_cb);
      if (seqr_item) begin
        seq_item.rst_n <= seqr_item.rst_n;
        seq_item.ltsm_state <= seqr_item.ltsm_state;
        seq_item.sampled_bit <= seqr_item.sampled_bit;
        seq_item.valid_en <= seqr_item.valid_en;
        seq_item.width_degrade_update <= seqr_item.width_degrade_update;
        seq_item.width_degrade <= seqr_item.width_degrade;
        seq_item.error_threshold <= seqr_item.error_threshold;
        seq_item.inject_error    <= seqr_item.inject_error;
      end
      else begin
        // no stimulus published yet (or agent configured passive): sample the bus
        seq_item.rst_n <= cfg.valid_checker_mbrx_vif.mon_cb.rst_n;
        seq_item.ltsm_state <= LTSM_states'(cfg.valid_checker_mbrx_vif.mon_cb.ltsm_state);
        seq_item.sampled_bit <= cfg.valid_checker_mbrx_vif.mon_cb.sampled_bit;
        seq_item.valid_en <= cfg.valid_checker_mbrx_vif.mon_cb.valid_en;
        seq_item.width_degrade_update <= cfg.valid_checker_mbrx_vif.mon_cb.width_degrade_update;
        seq_item.width_degrade <= cfg.valid_checker_mbrx_vif.mon_cb.width_degrade;
        seq_item.error_threshold <= cfg.valid_checker_mbrx_vif.mon_cb.error_threshold;
      end
      seq_item.seq_done <= cfg.valid_checker_mbrx_vif.mon_cb.seq_done;
      seq_item.detec_succ <= cfg.valid_checker_mbrx_vif.mon_cb.detec_succ;
      seq_item.valid_frame_error <= cfg.valid_checker_mbrx_vif.mon_cb.valid_frame_error;
      seq_item.chunk_error_free <= cfg.valid_checker_mbrx_vif.mon_cb.chunk_error_free;
      seq_item.chunk_errored <= cfg.valid_checker_mbrx_vif.mon_cb.chunk_errored;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_MONITOR_SVH
