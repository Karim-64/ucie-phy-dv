`ifndef BYTE_MAPPER_TEST_INTEGRITY_AND_INVARIANTS_TEST_SVH
`define BYTE_MAPPER_TEST_INTEGRITY_AND_INVARIANTS_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_integrity_and_invariants_test
// V-plan BM-08_TC01 (Byte conservation, invariants & long-run random, Very High):
//   Sequences: random_chunks
// -----------------------------------------------------------------------------
class Byte_Mapper_test_integrity_and_invariants_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_integrity_and_invariants_test)

  Byte_Mapper_seq_random_chunks seq_s1;

  function new(string name = "Byte_Mapper_test_integrity_and_invariants_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_random_chunks::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_INTEGRITY_AND_INVARIANTS_TEST_SVH
