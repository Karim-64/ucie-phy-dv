`ifndef LFSR_OPCODE_CORNER_TEST_SVH
`define LFSR_OPCODE_CORNER_TEST_SVH

// ---------------------------------------------------------------------------
//  Test 5: State Transitions, Zero-Gap Opcode Changes & Corners
//          (TC-13, TC-14, TC-15, TC-19, TC-23, TC-24, TC-25 + UI-4095/4096)
// ---------------------------------------------------------------------------
class lfsr_opcode_corner_test extends All_Lanes_LFSR_MBRX_base_test;
  `uvm_component_utils(lfsr_opcode_corner_test)

  function new(string name = "lfsr_opcode_corner_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function All_Lanes_LFSR_MBRX_base_sequence create_test_seq();
    return lfsr_opcode_corner_seq::type_id::create("seq");
  endfunction
endclass

`endif // LFSR_OPCODE_CORNER_TEST_SVH
