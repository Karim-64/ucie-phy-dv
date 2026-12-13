`ifndef BYTE_MAPPER_TEST_BACK_TO_BACK_CHUNKS_TEST_SVH
`define BYTE_MAPPER_TEST_BACK_TO_BACK_CHUNKS_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_back_to_back_chunks_test
// V-plan BM-07_TC01 (Back-to-back chunks, slot alignment & EN held high, High):
//   Sequences: gap_and_slot_sweep, en_held
// -----------------------------------------------------------------------------
class Byte_Mapper_test_back_to_back_chunks_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_back_to_back_chunks_test)

  Byte_Mapper_seq_gap_and_slot_sweep seq_s1;
  Byte_Mapper_seq_en_held            seq_s2;

  function new(string name = "Byte_Mapper_test_back_to_back_chunks_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_gap_and_slot_sweep::type_id::create("seq_s1");
    seq_s2 = Byte_Mapper_seq_en_held::type_id::create("seq_s2");
    seq_s1.start(env.agt.seqr);
    seq_s2.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_BACK_TO_BACK_CHUNKS_TEST_SVH
