`ifndef MBRX_TOP_DATA_SYNC_RA_SLOW_SC_MONITOR_SVH
`define MBRX_TOP_DATA_SYNC_RA_SLOW_SC_MONITOR_SVH

// Top-level override for reactive data_sync_ra_mbrx_slow_monitor applying the
// Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/. Broadcasts Comparison_Done & Faulty_Lanes_lsyn
// in Post-NBA of LCLK edge k (before Re-NBA).
class mbrx_top_data_sync_ra_slow_sc_monitor extends data_sync_ra_mbrx_slow_monitor;
  `uvm_component_utils(mbrx_top_data_sync_ra_slow_sc_monitor)

  function new(string name = "mbrx_top_data_sync_ra_slow_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = data_sync_ra_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.data_sync_ra_mbrx_vif.slow_mon_cb);
      seq_item.Req_Syn   <= cfg.data_sync_ra_mbrx_vif.slow_mon_cb.Req_Syn;
      seq_item.slow_data <= cfg.data_sync_ra_mbrx_vif.slow_mon_cb.slow_data;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_DATA_SYNC_RA_SLOW_SC_MONITOR_SVH
