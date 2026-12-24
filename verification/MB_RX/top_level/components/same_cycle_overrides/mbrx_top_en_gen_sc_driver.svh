`ifndef MBRX_TOP_EN_GEN_SC_DRIVER_SVH
`define MBRX_TOP_EN_GEN_SC_DRIVER_SVH

// Top-level factory override for Enable_Generator_MBRX_driver applying the
// Same-Cycle Reactive UVM Driver Pattern (initial @(drv_cb) before forever +
// @(drv_cb) at bottom before item_done) without editing ip_level/.
// Paired with seqr_aport.write(req) BEFORE finish_item(req) in mbrx_top_en_gen_base_seq.
class mbrx_top_en_gen_sc_driver extends Enable_Generator_MBRX_driver;
  `uvm_component_utils(mbrx_top_en_gen_sc_driver)

  function new(string name = "mbrx_top_en_gen_sc_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    @(cfg.Enable_Generator_MBRX_vif.drv_cb); // one-time sync to Edge 1 (prevents t=0 overwrite)
    forever begin
      seq_item_port.get_next_item(seq_item);

      cfg.Enable_Generator_MBRX_vif.drv_cb.RST_n                <= seq_item.RST_n;
      cfg.Enable_Generator_MBRX_vif.drv_cb.LTSM_State           <= seq_item.LTSM_State;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Width_Degrade        <= seq_item.Width_Degrade;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Width_Degrade_Update <= seq_item.Width_Degrade_Update;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Valid                <= seq_item.Valid;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Comparison_Done      <= seq_item.Comparison_Done;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Valid_Frame_Error    <= seq_item.Valid_Frame_Error;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Detec_succ           <= seq_item.Detec_succ;
      cfg.Enable_Generator_MBRX_vif.drv_cb.Test_Resp            <= seq_item.Test_Resp;

      @(cfg.Enable_Generator_MBRX_vif.drv_cb); // hold on bus 1 full cycle until edge k+1
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // MBRX_TOP_EN_GEN_SC_DRIVER_SVH
