`ifndef MBRX_TOP_ERR_THRESH_DRIVER_SVH
`define MBRX_TOP_ERR_THRESH_DRIVER_SVH

class mbrx_top_err_thresh_driver extends uvm_driver #(mbrx_top_err_thresh_seq_item);
  `uvm_component_utils(mbrx_top_err_thresh_driver)

  mbrx_top_err_thresh_drv_mon_cfg_obj cfg;
  mbrx_top_err_thresh_seq_item        seq_item;

  function new(string name = "mbrx_top_err_thresh_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(mbrx_top_err_thresh_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "mbrx_top_err_thresh_drv_mon_cfg_obj not found in config_db")
  endfunction

  // Same-Cycle Reactive UVM Pattern:
  //   1. One-time @(drv_cb) before forever prevents t=0 overwrite of item_1.
  //   2. Drive drv_cb.* <= ... before @(drv_cb) so drives land in Re-NBA of edge k.
  //   3. Hold for 1 cycle on @(drv_cb), then call item_done().
  //   Paired with seqr_aport.write(req) BEFORE finish_item(req) in base sequence.
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    @(cfg.err_thresh_vif.drv_cb);
    forever begin
      seq_item_port.get_next_item(seq_item);
      cfg.err_thresh_vif.drv_cb.Error_Threshold <= seq_item.Error_Threshold;
      @(cfg.err_thresh_vif.drv_cb);
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // MBRX_TOP_ERR_THRESH_DRIVER_SVH
