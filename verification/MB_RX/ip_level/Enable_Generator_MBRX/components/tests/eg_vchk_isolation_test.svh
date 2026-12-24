`ifndef EG_VCHK_ISOLATION_TEST_SVH
`define EG_VCHK_ISOLATION_TEST_SVH

class eg_vchk_isolation_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_vchk_isolation_test)

  function new(string name = "eg_vchk_isolation_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_vchk_isolation_seq seq = eg_vchk_isolation_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_VCHK_ISOLATION_TEST_SVH
