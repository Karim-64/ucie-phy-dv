`ifndef SBTX_ASYNC_RST_ALL_STATES_TEST_SVH
`define SBTX_ASYNC_RST_ALL_STATES_TEST_SVH

// T02: Asynchronous Reset Recovery in Every State [Corner Case]
class sbtx_async_rst_all_states_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_async_rst_all_states_test)

  function new(string name = "sbtx_async_rst_all_states_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_async_rst_all_states_seq seq;
    seq = sbtx_async_rst_all_states_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T02: sbtx_async_rst_all_states_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_ASYNC_RST_ALL_STATES_TEST_SVH
