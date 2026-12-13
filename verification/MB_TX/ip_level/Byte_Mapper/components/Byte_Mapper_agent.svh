`ifndef BYTE_MAPPER_AGENT_SVH
`define BYTE_MAPPER_AGENT_SVH

class Byte_Mapper_agent extends uvm_agent;
  `uvm_component_utils(Byte_Mapper_agent)

  Byte_Mapper_sequencer seqr;
  Byte_Mapper_driver drv;
  Byte_Mapper_monitor mon;

  Byte_Mapper_agt_cfg_obj cfg;
  Byte_Mapper_drv_mon_cfg_obj drv_mon_cfg;
  uvm_analysis_port#(Byte_Mapper_sequence_item) agt_aport;

  function new(string name = "Byte_Mapper_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(Byte_Mapper_agt_cfg_obj)::get(this, "", "cfg", cfg))
      `uvm_fatal("BYTE_MAPPER_AGENT", "Byte_Mapper_cfg_obj not found in config_db for Byte_Mapper_agent")

    drv_mon_cfg = Byte_Mapper_drv_mon_cfg_obj::type_id::create("drv_mon_cfg");
    drv_mon_cfg.Byte_Mapper_vif = cfg.Byte_Mapper_vif;

    uvm_config_db#(Byte_Mapper_drv_mon_cfg_obj)::set(this, "*", "cfg", drv_mon_cfg);

    if (cfg.is_active == UVM_ACTIVE) begin
      seqr = Byte_Mapper_sequencer::type_id::create("seqr", this);
      drv = Byte_Mapper_driver::type_id::create("drv", this);
    end

    mon = Byte_Mapper_monitor::type_id::create("mon", this);
    agt_aport = new("agt_aport", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
      seqr.seqr_aport.connect(mon.mon_aimp);
    end
    mon.mon_aport.connect(agt_aport);
  endfunction
endclass

`endif // BYTE_MAPPER_AGENT_SVH
