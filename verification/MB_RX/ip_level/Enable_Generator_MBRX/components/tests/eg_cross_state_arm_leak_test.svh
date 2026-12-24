`ifndef EG_CROSS_STATE_ARM_LEAK_TEST_SVH
`define EG_CROSS_STATE_ARM_LEAK_TEST_SVH

class eg_cross_state_arm_leak_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_cross_state_arm_leak_test)

  function new(string name = "eg_cross_state_arm_leak_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_cross_state_arm_leak_seq seq = eg_cross_state_arm_leak_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_CROSS_STATE_ARM_LEAK_TEST_SVH
