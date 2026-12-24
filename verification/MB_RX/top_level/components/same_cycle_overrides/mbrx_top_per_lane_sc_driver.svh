`ifndef MBRX_TOP_PER_LANE_SC_DRIVER_SVH
`define MBRX_TOP_PER_LANE_SC_DRIVER_SVH

// Top-level factory override for per_lane_mbrx_driver applying the
// Same-Cycle Reactive UVM Driver Pattern (initial @(drv_cb) before forever +
// @(drv_cb) at bottom before item_done) without editing ip_level/.
// Paired with seqr_aport.write(req) BEFORE finish_item(req) in mbrx_top_per_lane_base_seq.
class mbrx_top_per_lane_sc_driver extends per_lane_mbrx_driver;
  `uvm_component_utils(mbrx_top_per_lane_sc_driver)

  function new(string name = "mbrx_top_per_lane_sc_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    @(cfg.per_lane_mbrx_vif.drv_cb); // one-time sync to Edge 1 (prevents t=0 overwrite)
    forever begin
      seq_item_port.get_next_item(seq_item);

      cfg.per_lane_mbrx_vif.drv_cb.RST_n                <= seq_item.RST_n;
      cfg.per_lane_mbrx_vif.drv_cb.Width_Degrade_Update <= seq_item.Width_Degrade_Update;
      cfg.per_lane_mbrx_vif.drv_cb.Width_Degrade        <= seq_item.Width_Degrade;
      cfg.per_lane_mbrx_vif.drv_cb.LTSM_State           <= seq_item.LTSM_State;
      cfg.per_lane_mbrx_vif.drv_cb.Lanes_IDs            <= seq_item.Lanes_IDs;
      cfg.per_lane_mbrx_vif.drv_cb.LFSR_Pattern         <= seq_item.LFSR_Pattern;
      cfg.per_lane_mbrx_vif.drv_cb.Compare_ip           <= seq_item.Compare_ip;
      cfg.per_lane_mbrx_vif.drv_cb.Error_Threshold      <= seq_item.Error_Threshold;
      cfg.per_lane_mbrx_vif.drv_cb.Comparison_Type      <= seq_item.Comparison_Type;
      cfg.per_lane_mbrx_vif.drv_cb.Comparison_EN        <= seq_item.Comparison_EN;

      @(cfg.per_lane_mbrx_vif.drv_cb); // hold on bus 1 full cycle until edge k+1
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // MBRX_TOP_PER_LANE_SC_DRIVER_SVH
