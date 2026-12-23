`ifndef DEMAPPER_MBRX_MB_DRIVER_SVH
`define DEMAPPER_MBRX_MB_DRIVER_SVH

class Demapper_MBRX_MB_driver extends uvm_driver #(Demapper_MBRX_MB_sequence_item);
  `uvm_component_utils(Demapper_MBRX_MB_driver)

  Demapper_MBRX_MB_sequence_item seq_item;
  Demapper_MBRX_MB_drv_mon_cfg_obj cfg;

  function new(string name = "Demapper_MBRX_MB_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Demapper_MBRX_MB_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DEMAPPER_MBRX_MB_DRV", "Demapper_MBRX_MB_drv_mon_cfg_obj not found in config_db for Demapper_MBRX_MB_driver")
    seq_item = Demapper_MBRX_MB_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.Demapper_MBRX_vif.drv_cb);
      cfg.Demapper_MBRX_vif.drv_cb.r_rst_n <= seq_item.r_rst_n;
      cfg.Demapper_MBRX_vif.drv_cb.ip_bytes <= seq_item.ip_bytes;
      cfg.Demapper_MBRX_vif.drv_cb.valid_detected <= seq_item.valid_detected;
      cfg.Demapper_MBRX_vif.drv_cb.width_degrade_update <= seq_item.width_degrade_update;
      cfg.Demapper_MBRX_vif.drv_cb.width_degrade <= seq_item.width_degrade;
      cfg.Demapper_MBRX_vif.drv_cb.valid_frame_err <= seq_item.valid_frame_err;
      cfg.Demapper_MBRX_vif.drv_cb.dete_succ <= seq_item.dete_succ;
      cfg.Demapper_MBRX_vif.drv_cb.deser_done <= seq_item.deser_done;
      cfg.Demapper_MBRX_vif.drv_cb.ltsm_state <= seq_item.ltsm_state;

      seq_item_port.item_done();
    end
  endtask
endclass

`endif // DEMAPPER_MBRX_MB_DRIVER_SVH
