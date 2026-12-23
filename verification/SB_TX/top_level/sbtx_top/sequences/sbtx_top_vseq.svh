`ifndef SBTX_TOP_VSEQ_SVH
`define SBTX_TOP_VSEQ_SVH

class sbtx_top_vseq extends uvm_sequence#(uvm_sequence_item);
  `uvm_object_utils(sbtx_top_vseq)
  `uvm_declare_p_sequencer(sbtx_top_vseqr)

  sbtx_top_ctrl_mod_base_seq ctrl_mod_base_seq;
  sbtx_top_sbrx_sbinit_base_seq sbrx_sbinit_base_seq;
  // TODO: declare your scenario sequences here (one per agent per scenario)

  function new(string name = "sbtx_top_vseq");
    super.new(name);
  endfunction

  task body();
    ctrl_mod_base_seq = sbtx_top_ctrl_mod_base_seq::type_id::create("ctrl_mod_base_seq");
    sbrx_sbinit_base_seq = sbtx_top_sbrx_sbinit_base_seq::type_id::create("sbrx_sbinit_base_seq");

    // -------------------------------------------------------------------------
    // Scenario 0: base sequences on every active agent in parallel
    // -------------------------------------------------------------------------
    `uvm_info("SBTX_TOP_VSEQ", "Starting base sequences", UVM_LOW)
    fork
      if (p_sequencer.ctrl_mod_seqr != null) ctrl_mod_base_seq.start(p_sequencer.ctrl_mod_seqr);
      if (p_sequencer.sbrx_sbinit_seqr != null) sbrx_sbinit_base_seq.start(p_sequencer.sbrx_sbinit_seqr);
    join

    // TODO: add scenarios, e.g.
    //   fork
    //     <agt>_scenario_seq.start(p_sequencer.<AGT>_seqr);
    //     ...
    //   join

    `uvm_info("SBTX_TOP_VSEQ", "All Verification Scenarios Completed.", UVM_LOW)
  endtask
endclass

`endif // SBTX_TOP_VSEQ_SVH
