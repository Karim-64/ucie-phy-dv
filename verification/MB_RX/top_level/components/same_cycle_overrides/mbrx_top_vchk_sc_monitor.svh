`ifndef MBRX_TOP_VCHK_SC_MONITOR_SVH
`define MBRX_TOP_VCHK_SC_MONITOR_SVH

// Top-level factory override for passive valid_checker_mbrx_VC_monitor applying
// the Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/. Samples internal Width_Degrade_reg & Error_Threshold_reg
// along with Valid_Checker_U0 outputs in Post-NBA of edge k.
class mbrx_top_vchk_sc_monitor extends valid_checker_mbrx_VC_monitor;
  `uvm_component_utils(mbrx_top_vchk_sc_monitor)

  function new(string name = "mbrx_top_vchk_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = valid_checker_mbrx_VC_sequence_item::type_id::create("seq_item");
      @(cfg.valid_checker_mbrx_vif.mon_cb);
      seq_item.rst_n                <= cfg.valid_checker_mbrx_vif.mon_cb.rst_n;
      seq_item.ltsm_state           <= LTSM_states'(cfg.valid_checker_mbrx_vif.mon_cb.ltsm_state);
      seq_item.sampled_bit          <= cfg.valid_checker_mbrx_vif.mon_cb.sampled_bit;
      seq_item.valid_en             <= cfg.valid_checker_mbrx_vif.mon_cb.valid_en;
      seq_item.width_degrade_update <= cfg.valid_checker_mbrx_vif.mon_cb.width_degrade_update;
      seq_item.width_degrade        <= cfg.valid_checker_mbrx_vif.mon_cb.width_degrade;
      seq_item.error_threshold      <= cfg.valid_checker_mbrx_vif.mon_cb.error_threshold;
      seq_item.seq_done             <= cfg.valid_checker_mbrx_vif.mon_cb.seq_done;
      seq_item.detec_succ           <= cfg.valid_checker_mbrx_vif.mon_cb.detec_succ;
      seq_item.valid_frame_error    <= cfg.valid_checker_mbrx_vif.mon_cb.valid_frame_error;
      seq_item.chunk_error_free     <= cfg.valid_checker_mbrx_vif.mon_cb.chunk_error_free;
      seq_item.chunk_errored        <= cfg.valid_checker_mbrx_vif.mon_cb.chunk_errored;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_VCHK_SC_MONITOR_SVH
