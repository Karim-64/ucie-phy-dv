`ifndef BYTE_MAPPER_DRIVER_SVH
`define BYTE_MAPPER_DRIVER_SVH

// Byte_Mapper_driver.svh
// Driver for the Byte_Mapper sub-environment.
// Drives stimulus on the Byte_Mapper virtual interface using Byte_Mapper_sequence_item.

class Byte_Mapper_driver extends uvm_driver #(Byte_Mapper_sequence_item);
  `uvm_component_utils(Byte_Mapper_driver)

  Byte_Mapper_sequence_item seq_item;
  Byte_Mapper_drv_mon_cfg_obj cfg;

  function new(string name = "Byte_Mapper_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(Byte_Mapper_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("BYTE_MAPPER_DRV", "Byte_Mapper_drv_mon_cfg_obj not found in config_db for Byte_Mapper_driver")
    seq_item = Byte_Mapper_sequence_item::type_id::create("seq_item");
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item_port.get_next_item(seq_item);

      @(cfg.Byte_Mapper_vif.drv_cb);
      cfg.Byte_Mapper_vif.drv_cb.BYTE_MAP_EN <= seq_item.BYTE_MAP_EN; // 1'b1;
      cfg.Byte_Mapper_vif.drv_cb.width_degrade_LTSM_Synch <= seq_item.width_degrade_LTSM_Synch;
      cfg.Byte_Mapper_vif.drv_cb.lp_data_Synch <= seq_item.lp_data_Synch;

      // $display("%sDRIVER Time = %t%s", `COLOR_BLUE, $time, `COLOR_RESET);
      // $display("%sDRIVER BYTE_MAP_EN = %b%s", `COLOR_BLUE, seq_item.BYTE_MAP_EN, `COLOR_RESET);
      // $display("%sDRIVER lp_data_Synch = %h%s", `COLOR_BLUE, seq_item.lp_data_Synch, `COLOR_RESET);
      // $display("%sDRIVER width_degrade_LTSM_Synch = %b%s", `COLOR_BLUE, seq_item.width_degrade_LTSM_Synch, `COLOR_RESET);

      seq_item_port.item_done();
    end
  endtask
endclass

`endif // BYTE_MAPPER_DRIVER_SVH
