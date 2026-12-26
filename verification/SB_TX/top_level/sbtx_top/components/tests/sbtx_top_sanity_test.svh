`ifndef SBTX_TOP_SANITY_TEST_SVH
`define SBTX_TOP_SANITY_TEST_SVH

class sbtx_top_sanity_test extends sbtx_top_base_test;
  `uvm_component_utils(sbtx_top_sanity_test)

  sbtx_top_sanity_vseq sanity_vseq;

  function new(string name = "sbtx_top_sanity_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    sanity_vseq = sbtx_top_sanity_vseq::type_id::create("sanity_vseq");

    phase.raise_objection(this);
    sanity_vseq.start(env.vseqr);
    env.sb.wait_for_drain(50us);
    #100ns; // allow trailing status pulses to settle
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_TOP_SANITY_TEST_SVH
