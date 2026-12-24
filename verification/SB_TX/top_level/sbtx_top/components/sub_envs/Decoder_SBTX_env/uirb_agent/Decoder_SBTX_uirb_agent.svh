`ifndef DECODER_SBTX_UIRB_AGENT_SVH
`define DECODER_SBTX_UIRB_AGENT_SVH

class Decoder_SBTX_uirb_agent extends uvm_agent;
  `uvm_component_utils(Decoder_SBTX_uirb_agent)

  Decoder_SBTX_uirb_sequencer seqr;
  Decoder_SBTX_uirb_driver drv;
  Decoder_SBTX_uirb_monitor mon;

  Decoder_SBTX_uirb_agt_cfg_obj cfg;
  Decoder_SBTX_uirb_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(Decoder_SBTX_uirb_sequence_item) agt_aport;
  uvm_analysis_port#(Decoder_SBTX_uirb_sequence_item) agt_seqr_aport;

  uvm_analysis_export#(Decoder_SBTX_demux_sequence_item) demux_agt_aexp;

  function new(string name = "Decoder_SBTX_uirb_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Decoder_SBTX_uirb_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("DECODER_SBTX_UIRB_AGENT", "Decoder_SBTX_uirb_agt_cfg_obj not found in config_db for Decoder_SBTX_uirb_agent")

    drv_mon_cfg = Decoder_SBTX_uirb_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Decoder_SBTX_vif = cfg.Decoder_SBTX_vif;

    uvm_config_db#(Decoder_SBTX_uirb_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = Decoder_SBTX_uirb_sequencer::type_id::create("seqr", this);
      drv = Decoder_SBTX_uirb_driver::type_id::create("drv", this);

      demux_agt_aexp = new("demux_agt_aexp", this);
    end

    mon = Decoder_SBTX_uirb_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
    agt_seqr_aport = new("agt_seqr_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
      seqr.seqr_aport.connect(agt_seqr_aport);
      mon.mon_aport.connect(seqr.seqr_aexport);

      demux_agt_aexp.connect(seqr.demux_seqr_aexp);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // DECODER_SBTX_UIRB_AGENT_SVH
