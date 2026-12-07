`ifndef ASYNC_FIFO_SBRX_WRITE_IFACE_TEST_SVH
`define ASYNC_FIFO_SBRX_WRITE_IFACE_TEST_SVH

class async_fifo_sbrx_write_iface_test extends async_fifo_sbrx_base_test;
  `uvm_component_utils(async_fifo_sbrx_write_iface_test)

  function new(string name = "async_fifo_sbrx_write_iface_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    async_fifo_sbrx_write_iface_sequence seq;
    super.run_phase(phase);
    seq = async_fifo_sbrx_write_iface_sequence::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // ASYNC_FIFO_SBRX_WRITE_IFACE_TEST_SVH
