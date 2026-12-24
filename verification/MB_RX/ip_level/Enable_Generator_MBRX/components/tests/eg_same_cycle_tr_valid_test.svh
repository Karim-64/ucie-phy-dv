`ifndef EG_SAME_CYCLE_TR_VALID_TEST_SVH
`define EG_SAME_CYCLE_TR_VALID_TEST_SVH

class eg_same_cycle_tr_valid_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_same_cycle_tr_valid_test)

  function new(string name = "eg_same_cycle_tr_valid_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_same_cycle_tr_valid_seq seq = eg_same_cycle_tr_valid_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_SAME_CYCLE_TR_VALID_TEST_SVH
