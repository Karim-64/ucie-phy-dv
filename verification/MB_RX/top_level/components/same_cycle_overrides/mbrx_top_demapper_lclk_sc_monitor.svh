`ifndef MBRX_TOP_DEMAPPER_LCLK_SC_MONITOR_SVH
`define MBRX_TOP_DEMAPPER_LCLK_SC_MONITOR_SVH

// Top-level override for reactive Demapper_MBRX_LCLK_monitor applying the
// Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/. Broadcasts LCLK outputs in Post-NBA of edge k
// (before Re-NBA) for zero-cycle reaction in mbrx_top_vseq.
class mbrx_top_demapper_lclk_sc_monitor extends Demapper_MBRX_LCLK_monitor;
  `uvm_component_utils(mbrx_top_demapper_lclk_sc_monitor)

  function new(string name = "mbrx_top_demapper_lclk_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = Demapper_MBRX_LCLK_sequence_item::type_id::create("seq_item");
      @(cfg.Demapper_MBRX_vif.mon_cb);
      seq_item.l_rst_n    <= cfg.Demapper_MBRX_vif.mon_cb.l_rst_n;
      seq_item.mb_rx_done <= cfg.Demapper_MBRX_vif.mon_cb.mb_rx_done;
      seq_item.pl_data    <= cfg.Demapper_MBRX_vif.mon_cb.pl_data;
      seq_item.pl_valid   <= cfg.Demapper_MBRX_vif.mon_cb.pl_valid;
      seq_item.pl_error   <= cfg.Demapper_MBRX_vif.mon_cb.pl_error;
      seq_item.o_empty    <= cfg.Demapper_MBRX_vif.mon_cb.o_empty;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_DEMAPPER_LCLK_SC_MONITOR_SVH
