`ifndef VALID_CHECKER_MBRX_VC_DRIVER_SVH
`define VALID_CHECKER_MBRX_VC_DRIVER_SVH

class valid_checker_mbrx_VC_driver extends uvm_driver #(valid_checker_mbrx_VC_sequence_item);
  `uvm_component_utils(valid_checker_mbrx_VC_driver)

  valid_checker_mbrx_VC_sequence_item seq_item;
  valid_checker_mbrx_VC_drv_mon_cfg_obj cfg;

  function new(string name = "valid_checker_mbrx_VC_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(valid_checker_mbrx_VC_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALID_CHECKER_MBRX_VC_DRV", "valid_checker_mbrx_VC_drv_mon_cfg_obj not found in config_db for valid_checker_mbrx_VC_driver")
    seq_item = valid_checker_mbrx_VC_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.valid_checker_mbrx_vif.drv_cb);
      cfg.valid_checker_mbrx_vif.drv_cb.rst_n <= seq_item.rst_n;
      cfg.valid_checker_mbrx_vif.drv_cb.ltsm_state <= seq_item.ltsm_state;
      cfg.valid_checker_mbrx_vif.drv_cb.sampled_bit <= seq_item.sampled_bit;
      cfg.valid_checker_mbrx_vif.drv_cb.valid_en <= seq_item.valid_en;
      cfg.valid_checker_mbrx_vif.drv_cb.width_degrade_update <= seq_item.width_degrade_update;
      cfg.valid_checker_mbrx_vif.drv_cb.width_degrade <= seq_item.width_degrade;
      cfg.valid_checker_mbrx_vif.drv_cb.error_threshold <= seq_item.error_threshold;

      seq_item_port.item_done();
    end
  endtask
endclass

`endif // VALID_CHECKER_MBRX_VC_DRIVER_SVH
