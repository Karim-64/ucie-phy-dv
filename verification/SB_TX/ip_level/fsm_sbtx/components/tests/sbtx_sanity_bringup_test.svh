`ifndef SBTX_SANITY_BRINGUP_TEST_SVH
`define SBTX_SANITY_BRINGUP_TEST_SVH

// T01: Full SBINIT Bring-Up & Post-SBINIT Sanity
class sbtx_sanity_bringup_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_sanity_bringup_test)

  function new(string name = "sbtx_sanity_bringup_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_sanity_bringup_seq seq;
    seq = sbtx_sanity_bringup_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T01: sbtx_sanity_bringup_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_SANITY_BRINGUP_TEST_SVH
