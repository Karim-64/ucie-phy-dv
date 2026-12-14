`ifndef VALTRAIN_GENERATOR_MONITOR_SVH
`define VALTRAIN_GENERATOR_MONITOR_SVH

class VALTRAIN_Generator_monitor extends uvm_monitor;
  `uvm_component_utils(VALTRAIN_Generator_monitor)

  VALTRAIN_Generator_sequence_item seq_item;
  VALTRAIN_Generator_sequence_item seqr_item;
  VALTRAIN_Generator_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(VALTRAIN_Generator_sequence_item, VALTRAIN_Generator_monitor) mon_aimp;
  uvm_analysis_port#(VALTRAIN_Generator_sequence_item) mon_aport;

  function new(string name = "VALTRAIN_Generator_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(VALTRAIN_Generator_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("VALTRAIN_GENERATOR_MON", "VALTRAIN_Generator_cfg_obj not found in config_db for VALTRAIN_Generator_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(VALTRAIN_Generator_sequence_item t);
    seqr_item = VALTRAIN_Generator_sequence_item::type_id::create("seqr_item");
    seqr_item.VALTRAIN_EN = t.VALTRAIN_EN;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = VALTRAIN_Generator_sequence_item::type_id::create("seq_item");
      @(cfg.VALTRAIN_Generator_vif.mon_cb);
      if (seqr_item) begin
        seq_item.VALTRAIN_EN <= seqr_item.VALTRAIN_EN;
      end
      seq_item.Valid <= cfg.VALTRAIN_Generator_vif.mon_cb.Valid;
      seq_item.VLD_SER_EN <= cfg.VALTRAIN_Generator_vif.mon_cb.VLD_SER_EN;
      seq_item.Done_1 <= cfg.VALTRAIN_Generator_vif.mon_cb.Done_1;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // VALTRAIN_GENERATOR_MONITOR_SVH
