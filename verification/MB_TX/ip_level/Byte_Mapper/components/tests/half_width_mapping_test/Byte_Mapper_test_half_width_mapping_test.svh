`ifndef BYTE_MAPPER_TEST_HALF_WIDTH_MAPPING_TEST_SVH
`define BYTE_MAPPER_TEST_HALF_WIDTH_MAPPING_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_half_width_mapping_test
// V-plan BM-04_TC01 (Half width mapping, lower and upper, inactive lanes, Very High):
//   Sequences: half_width_mapping
// -----------------------------------------------------------------------------
class Byte_Mapper_test_half_width_mapping_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_half_width_mapping_test)

  Byte_Mapper_seq_half_width_mapping seq_s1;

  function new(string name = "Byte_Mapper_test_half_width_mapping_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_half_width_mapping::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_HALF_WIDTH_MAPPING_TEST_SVH
