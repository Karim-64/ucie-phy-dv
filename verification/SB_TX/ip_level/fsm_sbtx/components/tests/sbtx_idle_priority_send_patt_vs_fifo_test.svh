`ifndef SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_TEST_SVH
`define SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_TEST_SVH

// T13: IDLE Arbitration: Send_Pattern Preempts Non-Empty FIFO [Corner Case]
class sbtx_idle_priority_send_patt_vs_fifo_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_idle_priority_send_patt_vs_fifo_test)

  function new(string name = "sbtx_idle_priority_send_patt_vs_fifo_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_idle_priority_send_patt_vs_fifo_seq seq;
    seq = sbtx_idle_priority_send_patt_vs_fifo_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T13: sbtx_idle_priority_send_patt_vs_fifo_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_IDLE_PRIORITY_SEND_PATT_VS_FIFO_TEST_SVH
