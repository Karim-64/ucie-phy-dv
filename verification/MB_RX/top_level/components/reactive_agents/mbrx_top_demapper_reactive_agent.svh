`ifndef MBRX_TOP_DEMAPPER_REACTIVE_AGENT_SVH
`define MBRX_TOP_DEMAPPER_REACTIVE_AGENT_SVH

// REACTIVE LCLK agent (monitor + sequencer, NO driver) wrapping the reused
// Demapper_MBRX_LCLK_monitor and Demapper_MBRX_LCLK_sequencer.
// Monitors MR_IF.pl_data, pl_valid, pl_error, mb_rx_done (ignores o_full/o_empty).
class mbrx_top_demapper_reactive_agent extends uvm_agent;
  `uvm_component_utils(mbrx_top_demapper_reactive_agent)

  Demapper_MBRX_LCLK_agt_cfg_obj     cfg;
  Demapper_MBRX_LCLK_drv_mon_cfg_obj drv_mon_cfg;

  Demapper_MBRX_LCLK_monitor   mon;
  Demapper_MBRX_LCLK_sequencer seqr;

  uvm_analysis_port #(Demapper_MBRX_LCLK_sequence_item) agt_aport;

  function new(string name = "mbrx_top_demapper_reactive_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(Demapper_MBRX_LCLK_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "Demapper_MBRX_LCLK_agt_cfg_obj not found in config_db")

    drv_mon_cfg = Demapper_MBRX_LCLK_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Demapper_MBRX_vif = cfg.Demapper_MBRX_vif;
    uvm_config_db#(Demapper_MBRX_LCLK_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    agt_aport = new("agt_aport", this);
    mon       = Demapper_MBRX_LCLK_monitor::type_id::create("mon", this);
    seqr      = Demapper_MBRX_LCLK_sequencer::type_id::create("seqr", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // Reactive feedback (mon -> seqr) + broadcast to demapper_tlm_assembler & top_out_tlm_assembler
    mon.mon_aport.connect(seqr.seqr_aexport);
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // MBRX_TOP_DEMAPPER_REACTIVE_AGENT_SVH
