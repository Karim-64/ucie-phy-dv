`ifndef SBTX_FIFO_2PHASE_EMPTY_BUBBLE_TEST_SVH
`define SBTX_FIFO_2PHASE_EMPTY_BUBBLE_TEST_SVH

// T12: 2-Phase Message with Inter-Phase FIFO Empty Bubble [Corner Case]
class sbtx_fifo_2phase_empty_bubble_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_fifo_2phase_empty_bubble_test)

  function new(string name = "sbtx_fifo_2phase_empty_bubble_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_fifo_2phase_empty_bubble_seq seq;
    seq = sbtx_fifo_2phase_empty_bubble_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T12: sbtx_fifo_2phase_empty_bubble_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_FIFO_2PHASE_EMPTY_BUBBLE_TEST_SVH
