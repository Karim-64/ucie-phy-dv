`ifndef EG_ALL_STATES_SWEEP_TEST_SVH
`define EG_ALL_STATES_SWEEP_TEST_SVH

class eg_all_states_sweep_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_all_states_sweep_test)

  function new(string name = "eg_all_states_sweep_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_all_states_sweep_seq seq = eg_all_states_sweep_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_ALL_STATES_SWEEP_TEST_SVH
