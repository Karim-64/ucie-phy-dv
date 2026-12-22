`ifndef DECODER_SBTX_CONTROL_AGENT_SVH
`define DECODER_SBTX_CONTROL_AGENT_SVH

class Decoder_SBTX_control_agent extends uvm_agent;
  `uvm_component_utils(Decoder_SBTX_control_agent)

  Decoder_SBTX_control_sequencer seqr;
  Decoder_SBTX_control_driver drv;
  Decoder_SBTX_control_monitor mon;

  Decoder_SBTX_control_agt_cfg_obj cfg;
  Decoder_SBTX_control_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(Decoder_SBTX_control_sequence_item) agt_aport;

  function new(string name = "Decoder_SBTX_control_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Decoder_SBTX_control_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_CONTROL_AGENT", "Decoder_SBTX_control_agt_cfg_obj not found in config_db for Decoder_SBTX_control_agent")

    drv_mon_cfg = Decoder_SBTX_control_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Decoder_SBTX_vif = cfg.Decoder_SBTX_vif;

    uvm_config_db#(Decoder_SBTX_control_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = Decoder_SBTX_control_sequencer::type_id::create("seqr", this);
      drv = Decoder_SBTX_control_driver::type_id::create("drv", this);
    end

    mon = Decoder_SBTX_control_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
      mon.mon_aport.connect(seqr.seqr_aexport);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // DECODER_SBTX_CONTROL_AGENT_SVH
