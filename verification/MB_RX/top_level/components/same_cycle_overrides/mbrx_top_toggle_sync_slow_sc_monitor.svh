`ifndef MBRX_TOP_TOGGLE_SYNC_SLOW_SC_MONITOR_SVH
`define MBRX_TOP_TOGGLE_SYNC_SLOW_SC_MONITOR_SVH

// Top-level override for reactive toggle_synchronizer_slow_monitor applying the
// Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/. Used by both vfe_sync_agt (U0) and detec_sync_agt (U1).
class mbrx_top_toggle_sync_slow_sc_monitor extends toggle_synchronizer_slow_monitor;
  `uvm_component_utils(mbrx_top_toggle_sync_slow_sc_monitor)

  function new(string name = "mbrx_top_toggle_sync_slow_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = toggle_synchronizer_slow_sequence_item::type_id::create("seq_item");
      @(cfg.toggle_synchronizer_slow_vif.mon_cb);
      seq_item.s_rst_n   <= cfg.toggle_synchronizer_slow_vif.mon_cb.s_rst_n;
      seq_item.event_out <= cfg.toggle_synchronizer_slow_vif.mon_cb.event_out;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_TOGGLE_SYNC_SLOW_SC_MONITOR_SVH
