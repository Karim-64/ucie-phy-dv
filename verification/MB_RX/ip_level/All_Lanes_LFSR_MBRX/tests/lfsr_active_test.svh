`ifndef LFSR_ACTIVE_TEST_SVH
`define LFSR_ACTIVE_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 4: ACTIVE Serial Descrambling, Idle Freeze & Long Burst
//          (TC-09, TC-10, TC-11, TC-12)
// ---------------------------------------------------------------------------
class lfsr_active_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_active_test)

  function new(string name = "lfsr_active_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_active_seq::type_id::create("seq");
  endfunction
endclass

`endif // LFSR_ACTIVE_TEST_SVH
