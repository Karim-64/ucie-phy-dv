`ifndef ALL_LANES_LFSR_MBRX_DRIVER_SVH
`define ALL_LANES_LFSR_MBRX_DRIVER_SVH

// All_Lanes_LFSR_MBRX_driver.svh
// Driver for the All_Lanes_LFSR_MBRX sub-environment.
// Drives stimulus on the All_Lanes_LFSR_MBRX virtual interface using All_Lanes_LFSR_MBRX_sequence_item.

class All_Lanes_LFSR_MBRX_driver extends uvm_driver #(All_Lanes_LFSR_MBRX_sequence_item);
  `uvm_component_utils(All_Lanes_LFSR_MBRX_driver)

  All_Lanes_LFSR_MBRX_sequence_item seq_item;
  All_Lanes_LFSR_MBRX_drv_mon_cfg_obj cfg;

  function new(string name = "All_Lanes_LFSR_MBRX_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(All_Lanes_LFSR_MBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_LFSR_MBRX_DRV", "All_Lanes_LFSR_MBRX_drv_mon_cfg_obj not found in config_db for All_Lanes_LFSR_MBRX_driver")
    seq_item = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.All_Lanes_LFSR_MBRX_vif.drv_cb);
      cfg.All_Lanes_LFSR_MBRX_vif.drv_cb.RST_n <= seq_item.RST_n;
      cfg.All_Lanes_LFSR_MBRX_vif.drv_cb.Opcode_Synch <= seq_item.Opcode_Synch;
      cfg.All_Lanes_LFSR_MBRX_vif.drv_cb.EN <= seq_item.EN;
      cfg.All_Lanes_LFSR_MBRX_vif.drv_cb.Data_In <= seq_item.Data_In;
      cfg.All_Lanes_LFSR_MBRX_vif.drv_cb.SEL_3 <= seq_item.SEL_3;
      seq_item_port.item_done();
    end
  endtask
endclass

`endif // ALL_LANES_LFSR_MBRX_DRIVER_SVH
