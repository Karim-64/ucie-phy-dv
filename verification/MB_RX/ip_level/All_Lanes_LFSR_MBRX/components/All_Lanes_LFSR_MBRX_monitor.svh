`ifndef ALL_LANES_LFSR_MBRX_MONITOR_SVH
`define ALL_LANES_LFSR_MBRX_MONITOR_SVH

class All_Lanes_LFSR_MBRX_monitor extends uvm_monitor;
  `uvm_component_utils(All_Lanes_LFSR_MBRX_monitor)

  All_Lanes_LFSR_MBRX_sequence_item seq_item;
  All_Lanes_LFSR_MBRX_sequence_item seqr_item;
  All_Lanes_LFSR_MBRX_drv_mon_cfg_obj cfg;
  uvm_analysis_imp#(All_Lanes_LFSR_MBRX_sequence_item, All_Lanes_LFSR_MBRX_monitor) mon_aimp;
  uvm_analysis_port#(All_Lanes_LFSR_MBRX_sequence_item) mon_aport;

  function new(string name = "All_Lanes_LFSR_MBRX_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(All_Lanes_LFSR_MBRX_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("ALL_LANES_LFSR_MBRX_MON", "All_Lanes_LFSR_MBRX_cfg_obj not found in config_db for All_Lanes_LFSR_MBRX_monitor")
    mon_aport = new("mon_aport", this);
    mon_aimp = new("mon_aimp", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  function void write(All_Lanes_LFSR_MBRX_sequence_item t);
    seqr_item = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("seqr_item");
    seqr_item.RST_n = t.RST_n;
    seqr_item.Opcode_Synch = t.Opcode_Synch;
    seqr_item.EN = t.EN;
    seqr_item.Data_In = t.Data_In;
    seqr_item.SEL_3 = t.SEL_3;
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = All_Lanes_LFSR_MBRX_sequence_item::type_id::create("seq_item");
      @(cfg.All_Lanes_LFSR_MBRX_vif.mon_cb);
      if (seqr_item) begin
        seq_item.RST_n <= seqr_item.RST_n;
        seq_item.Opcode_Synch <= seqr_item.Opcode_Synch;
        seq_item.EN <= seqr_item.EN;
        seq_item.Data_In <= seqr_item.Data_In;
        seq_item.SEL_3 <= seqr_item.SEL_3;
      end
      seq_item.Data_Out <= cfg.All_Lanes_LFSR_MBRX_vif.mon_cb.Data_Out;
      #1step mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // ALL_LANES_LFSR_MBRX_MONITOR_SVH
