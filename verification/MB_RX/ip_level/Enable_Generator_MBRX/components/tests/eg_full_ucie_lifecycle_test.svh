`ifndef EG_FULL_UCIE_LIFECYCLE_TEST_SVH
`define EG_FULL_UCIE_LIFECYCLE_TEST_SVH

class eg_full_ucie_lifecycle_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_full_ucie_lifecycle_test)

  function new(string name = "eg_full_ucie_lifecycle_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_full_ucie_lifecycle_seq seq = eg_full_ucie_lifecycle_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_FULL_UCIE_LIFECYCLE_TEST_SVH
