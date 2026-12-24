`ifndef MBRX_TOP_DESER_SC_MONITOR_SVH
`define MBRX_TOP_DESER_SC_MONITOR_SVH

// Top-level factory override for passive all_lanes_deserializers_mbrx_monitor applying
// the Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/.
class mbrx_top_deser_sc_monitor extends all_lanes_deserializers_mbrx_monitor;
  `uvm_component_utils(mbrx_top_deser_sc_monitor)

  function new(string name = "mbrx_top_deser_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = all_lanes_deserializers_mbrx_sequence_item::type_id::create("seq_item");
      @(cfg.all_lanes_deserializers_mbrx_vif.mon_cb);
      seq_item.All_Lanes <= cfg.all_lanes_deserializers_mbrx_vif.mon_cb.All_Lanes;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_DESER_SC_MONITOR_SVH
