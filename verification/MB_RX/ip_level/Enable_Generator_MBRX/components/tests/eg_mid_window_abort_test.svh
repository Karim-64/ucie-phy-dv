`ifndef EG_MID_WINDOW_ABORT_TEST_SVH
`define EG_MID_WINDOW_ABORT_TEST_SVH

class eg_mid_window_abort_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_mid_window_abort_test)

  function new(string name = "eg_mid_window_abort_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_mid_window_abort_seq seq = eg_mid_window_abort_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_MID_WINDOW_ABORT_TEST_SVH
