`ifndef EG_ASYNC_RESET_TEST_SVH
`define EG_ASYNC_RESET_TEST_SVH

class eg_async_reset_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_async_reset_test)

  function new(string name = "eg_async_reset_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_async_reset_seq seq = eg_async_reset_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_ASYNC_RESET_TEST_SVH
