`ifndef SBTX_FIFO_1PHASE_2PHASE_SER_DONE_TEST_SVH
`define SBTX_FIFO_1PHASE_2PHASE_SER_DONE_TEST_SVH

// T11: FWFT 1-Phase (96c) vs. Back-to-Back 2-Phase (193c) & Ser_Done
class sbtx_fifo_1phase_2phase_ser_done_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_fifo_1phase_2phase_ser_done_test)

  function new(string name = "sbtx_fifo_1phase_2phase_ser_done_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_fifo_1phase_2phase_ser_done_seq seq;
    seq = sbtx_fifo_1phase_2phase_ser_done_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T11: sbtx_fifo_1phase_2phase_ser_done_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_FIFO_1PHASE_2PHASE_SER_DONE_TEST_SVH
