`ifndef EG_PREMATURE_STATE_CHANGE_TEST_SVH
`define EG_PREMATURE_STATE_CHANGE_TEST_SVH

class eg_premature_state_change_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_premature_state_change_test)

  function new(string name = "eg_premature_state_change_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_premature_state_change_seq seq = eg_premature_state_change_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_PREMATURE_STATE_CHANGE_TEST_SVH
