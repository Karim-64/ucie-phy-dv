`ifndef FSM_SBTX_DRIVER_SVH
`define FSM_SBTX_DRIVER_SVH

// fsm_sbtx_driver.svh
// Driver for the fsm_sbtx sub-environment.
// Drives stimulus on the fsm_sbtx virtual interface using fsm_sbtx_sequence_item.

class fsm_sbtx_driver extends uvm_driver #(fsm_sbtx_sequence_item);
  `uvm_component_utils(fsm_sbtx_driver)

  fsm_sbtx_sequence_item seq_item;
  fsm_sbtx_drv_mon_cfg_obj cfg;

  function new(string name = "fsm_sbtx_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(fsm_sbtx_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("FSM_SBTX_DRV", "fsm_sbtx_drv_mon_cfg_obj not found in config_db for fsm_sbtx_driver")
    seq_item = fsm_sbtx_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.fsm_sbtx_vif.drv_cb);
      cfg.fsm_sbtx_vif.drv_cb.RST_n          <= seq_item.RST_n;
      cfg.fsm_sbtx_vif.drv_cb.OPCODE         <= seq_item.OPCODE;
      cfg.fsm_sbtx_vif.drv_cb.Patt_Recev     <= seq_item.Patt_Recev;
      cfg.fsm_sbtx_vif.drv_cb.Send_Pattern   <= seq_item.Send_Pattern;
      cfg.fifo_bfm_vif.drv_cb.fifo_wr        <= seq_item.fifo_wr;
      cfg.fifo_bfm_vif.drv_cb.data_marker_in <= seq_item.data_marker_in;

      // handled by the BFM
      // cfg.fsm_sbtx_vif.drv_cb.Empty_Flag <= seq_item.Empty_Flag;
      // cfg.fsm_sbtx_vif.drv_cb.Data_Marker_Out <= seq_item.Data_Marker_Out;
      // cfg.fsm_sbtx_vif.drv_cb.alarm_64 <= seq_item.alarm_64;
      // cfg.fsm_sbtx_vif.drv_cb.alarm_32 <= seq_item.alarm_32;
      // cfg.fsm_sbtx_vif.drv_cb.alarm_1ms <= seq_item.alarm_1ms;
      // cfg.fsm_sbtx_vif.drv_cb.patt_alarm <= seq_item.patt_alarm;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // FSM_SBTX_DRIVER_SVH
