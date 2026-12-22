`ifndef BYTE_MAPPER_TEST_FULL_WIDTH_MAPPING_TEST_SVH
`define BYTE_MAPPER_TEST_FULL_WIDTH_MAPPING_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_full_width_mapping_test
// V-plan BM-03_TC01 (Full width mapping, width = 11, Very High):
//   Sequences: full_width_mapping
// -----------------------------------------------------------------------------
class Byte_Mapper_test_full_width_mapping_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_full_width_mapping_test)

  Byte_Mapper_seq_full_width_mapping seq_s1;

  function new(string name = "Byte_Mapper_test_full_width_mapping_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_full_width_mapping::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_FULL_WIDTH_MAPPING_TEST_SVH
