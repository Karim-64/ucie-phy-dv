`ifndef EG_CROSS_DOMAIN_TERM_TEST_SVH
`define EG_CROSS_DOMAIN_TERM_TEST_SVH

class eg_cross_domain_term_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_cross_domain_term_test)

  function new(string name = "eg_cross_domain_term_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_cross_domain_term_seq seq = eg_cross_domain_term_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_CROSS_DOMAIN_TERM_TEST_SVH
