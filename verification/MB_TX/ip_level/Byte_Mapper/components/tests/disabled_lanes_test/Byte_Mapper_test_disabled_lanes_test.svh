`ifndef BYTE_MAPPER_TEST_DISABLED_LANES_TEST_SVH
`define BYTE_MAPPER_TEST_DISABLED_LANES_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_disabled_lanes_test
// V-plan BM-02_TC01 (Disabled lanes, width = 00, Very High):
//   Sequences: width00_outputs
// -----------------------------------------------------------------------------
class Byte_Mapper_test_disabled_lanes_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_disabled_lanes_test)

  Byte_Mapper_seq_width00_outputs seq_s1;

  function new(string name = "Byte_Mapper_test_disabled_lanes_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_width00_outputs::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_DISABLED_LANES_TEST_SVH
