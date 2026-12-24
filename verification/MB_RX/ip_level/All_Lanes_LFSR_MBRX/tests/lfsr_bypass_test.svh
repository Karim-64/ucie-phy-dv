`ifndef LFSR_BYPASS_TEST_SVH
`define LFSR_BYPASS_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 2: Transparent Bypass Verification (TC-03, TC-04, TC-21)
// ---------------------------------------------------------------------------
class lfsr_bypass_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_bypass_test)

  function new(string name = "lfsr_bypass_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_bypass_seq::type_id::create("seq");
  endfunction
endclass

`endif // LFSR_BYPASS_TEST_SVH
