`ifndef SBTX_FULL_CONSTRAINED_RANDOM_STRESS_TEST_SVH
`define SBTX_FULL_CONSTRAINED_RANDOM_STRESS_TEST_SVH

// T17: Multi-Seed Full-Protocol Constrained-Random Soak & Closure
class sbtx_full_constrained_random_stress_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_full_constrained_random_stress_test)

  function new(string name = "sbtx_full_constrained_random_stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_full_constrained_random_stress_seq seq;
    seq = sbtx_full_constrained_random_stress_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T17: sbtx_full_constrained_random_stress_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_FULL_CONSTRAINED_RANDOM_STRESS_TEST_SVH
