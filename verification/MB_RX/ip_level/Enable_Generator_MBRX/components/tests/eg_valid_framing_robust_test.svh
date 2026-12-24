`ifndef EG_VALID_FRAMING_ROBUST_TEST_SVH
`define EG_VALID_FRAMING_ROBUST_TEST_SVH

class eg_valid_framing_robust_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_valid_framing_robust_test)

  function new(string name = "eg_valid_framing_robust_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_valid_framing_robust_seq seq = eg_valid_framing_robust_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_VALID_FRAMING_ROBUST_TEST_SVH
