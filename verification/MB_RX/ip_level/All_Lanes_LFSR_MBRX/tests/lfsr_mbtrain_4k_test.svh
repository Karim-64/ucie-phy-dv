`ifndef LFSR_MBTRAIN_4K_TEST_SVH
`define LFSR_MBTRAIN_4K_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 3: MBTRAIN 4K-UI Pattern Generation & Same-State Reseed
//          (TC-05, TC-06, TC-07, TC-08, TC-16, TC-17, TC-18)
// ---------------------------------------------------------------------------
class lfsr_mbtrain_4k_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_mbtrain_4k_test)

  function new(string name = "lfsr_mbtrain_4k_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_mbtrain_4k_seq::type_id::create("seq");
  endfunction
endclass

`endif // LFSR_MBTRAIN_4K_TEST_SVH
