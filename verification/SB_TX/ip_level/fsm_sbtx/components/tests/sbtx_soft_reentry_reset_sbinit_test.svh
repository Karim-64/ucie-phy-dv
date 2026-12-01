`ifndef SBTX_SOFT_REENTRY_RESET_SBINIT_TEST_SVH
`define SBTX_SOFT_REENTRY_RESET_SBINIT_TEST_SVH

// T06: Soft Re-Entry to RESET_SBINIT Without Hardware Reset [Corner Case]
class sbtx_soft_reentry_reset_sbinit_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_soft_reentry_reset_sbinit_test)

  function new(string name = "sbtx_soft_reentry_reset_sbinit_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_soft_reentry_reset_sbinit_seq seq;
    seq = sbtx_soft_reentry_reset_sbinit_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T06: sbtx_soft_reentry_reset_sbinit_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_SOFT_REENTRY_RESET_SBINIT_TEST_SVH
