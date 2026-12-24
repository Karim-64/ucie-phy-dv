`ifndef EG_RANDOM_STRESS_TEST_SVH
`define EG_RANDOM_STRESS_TEST_SVH

class eg_random_stress_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_random_stress_test)

  function new(string name = "eg_random_stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_random_stress_seq seq = eg_random_stress_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_RANDOM_STRESS_TEST_SVH
