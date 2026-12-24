`ifndef MBRX_TOP_LFSR_SC_MONITOR_SVH
`define MBRX_TOP_LFSR_SC_MONITOR_SVH

// Top-level factory override for passive All_Lanes_LFSR_MBRX_monitor applying
// the Same-Cycle Reactive UVM Monitor Pattern (->> nba_done; @(nba_done);)
// without editing ip_level/.
class mbrx_top_lfsr_sc_monitor extends All_Lanes_LFSR_MBRX_monitor;
  `uvm_component_utils(mbrx_top_lfsr_sc_monitor)

  function new(string name = "mbrx_top_lfsr_sc_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    event nba_done;
    forever begin
      seq_item = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("seq_item");
      @(cfg.All_Lanes_LFSR_MBRX_vif.mon_cb);
      seq_item.Data_Out <= cfg.All_Lanes_LFSR_MBRX_vif.mon_cb.Data_Out;
      ->> nba_done;
      @(nba_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // MBRX_TOP_LFSR_SC_MONITOR_SVH
