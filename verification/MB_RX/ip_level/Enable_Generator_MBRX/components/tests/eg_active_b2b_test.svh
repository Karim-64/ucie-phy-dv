`ifndef EG_ACTIVE_B2B_TEST_SVH
`define EG_ACTIVE_B2B_TEST_SVH

class eg_active_b2b_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_active_b2b_test)

  function new(string name = "eg_active_b2b_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_active_b2b_seq seq = eg_active_b2b_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_ACTIVE_B2B_TEST_SVH
