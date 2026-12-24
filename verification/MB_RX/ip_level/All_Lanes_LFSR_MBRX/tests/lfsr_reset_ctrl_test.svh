`ifndef LFSR_RESET_CTRL_TEST_SVH
`define LFSR_RESET_CTRL_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 1: Reset, Post-Reset Sync & Control Cross Matrix (TC-01, TC-02, TC-20, TC-22)
// ---------------------------------------------------------------------------
class lfsr_reset_ctrl_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_reset_ctrl_test)

  function new(string name = "lfsr_reset_ctrl_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_reset_ctrl_seq::type_id::create("seq");
  endfunction
endclass

`endif // LFSR_RESET_CTRL_TEST_SVH
