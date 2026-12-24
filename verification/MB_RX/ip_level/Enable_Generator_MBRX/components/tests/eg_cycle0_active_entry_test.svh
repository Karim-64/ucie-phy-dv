`ifndef EG_CYCLE0_ACTIVE_ENTRY_TEST_SVH
`define EG_CYCLE0_ACTIVE_ENTRY_TEST_SVH

class eg_cycle0_active_entry_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_cycle0_active_entry_test)

  function new(string name = "eg_cycle0_active_entry_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_cycle0_active_entry_seq seq = eg_cycle0_active_entry_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_CYCLE0_ACTIVE_ENTRY_TEST_SVH
