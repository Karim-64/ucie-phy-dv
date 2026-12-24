`ifndef EG_STATE_CHG_TEST_RESP_TEST_SVH
`define EG_STATE_CHG_TEST_RESP_TEST_SVH

class eg_state_chg_test_resp_test extends Enable_Generator_MBRX_base_test;
  `uvm_component_utils(eg_state_chg_test_resp_test)

  function new(string name = "eg_state_chg_test_resp_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    eg_state_chg_test_resp_seq seq = eg_state_chg_test_resp_seq::type_id::create("seq");
    run_seq(phase, seq);
  endtask
endclass

`endif // EG_STATE_CHG_TEST_RESP_TEST_SVH
