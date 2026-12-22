`ifndef DECODER_SBTX_DEMUX_MONITOR_SVH
`define DECODER_SBTX_DEMUX_MONITOR_SVH

class Decoder_SBTX_demux_monitor extends uvm_monitor;
  `uvm_component_utils(Decoder_SBTX_demux_monitor)

  Decoder_SBTX_demux_sequence_item seq_item;
  Decoder_SBTX_demux_drv_mon_cfg_obj cfg;
  uvm_analysis_port#(Decoder_SBTX_demux_sequence_item) mon_aport;

  event sample_done;

  function new(string name = "Decoder_SBTX_demux_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Decoder_SBTX_demux_drv_mon_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_DEMUX_MON", "Decoder_SBTX_demux_drv_mon_cfg_obj not found in config_db for Decoder_SBTX_demux_monitor")
    mon_aport = new("mon_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      seq_item = Decoder_SBTX_demux_sequence_item::type_id::create("seq_item");
      @(cfg.Decoder_SBTX_vif.mon_cb);
      seq_item.sel <= cfg.Decoder_SBTX_vif.mon_cb.sel;
      seq_item.output_message <= cfg.Decoder_SBTX_vif.mon_cb.output_message;
      seq_item.credit <= cfg.Decoder_SBTX_vif.mon_cb.credit;

      // to uirb
      seq_item.dout0 <= (cfg.Decoder_SBTX_vif.mon_cb.sel === 2'b00) ? cfg.Decoder_SBTX_vif.mon_cb.output_message : '0;
      ->> sample_done;
      @(sample_done);
      mon_aport.write(seq_item);
    end
  endtask
endclass

`endif // DECODER_SBTX_DEMUX_MONITOR_SVH
