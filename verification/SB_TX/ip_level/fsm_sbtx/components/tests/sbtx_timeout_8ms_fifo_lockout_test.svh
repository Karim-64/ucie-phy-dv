`ifndef SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_TEST_SVH
`define SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_TEST_SVH

// T05: 8 ms Alternation Timeout & Post-Timeout FIFO Lockout
class sbtx_timeout_8ms_fifo_lockout_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_timeout_8ms_fifo_lockout_test)

  function new(string name = "sbtx_timeout_8ms_fifo_lockout_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_timeout_8ms_fifo_lockout_seq seq;
    seq = sbtx_timeout_8ms_fifo_lockout_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T05: sbtx_timeout_8ms_fifo_lockout_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_TIMEOUT_8MS_FIFO_LOCKOUT_TEST_SVH
