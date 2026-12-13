`ifndef BYTE_MAPPER_TEST_MID_CHUNK_CHANGE_TEST_SVH
`define BYTE_MAPPER_TEST_MID_CHUNK_CHANGE_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_mid_chunk_change_test
// V-plan BM-06_TC01 (Data change, EN drop and width change between chunks, Very High):
//   Sequences: data_change, en_drop, width_change_between_chunks
// -----------------------------------------------------------------------------
class Byte_Mapper_test_mid_chunk_change_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_mid_chunk_change_test)

  Byte_Mapper_seq_data_change             seq_s1;
  Byte_Mapper_seq_en_drop                 seq_s2;
  Byte_Mapper_seq_width_change_between_chunks seq_s3;

  function new(string name = "Byte_Mapper_test_mid_chunk_change_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_data_change::type_id::create("seq_s1");
    seq_s2 = Byte_Mapper_seq_en_drop::type_id::create("seq_s2");
    seq_s3 = Byte_Mapper_seq_width_change_between_chunks::type_id::create("seq_s3");
    seq_s1.start(env.agt.seqr);
    seq_s2.start(env.agt.seqr);
    seq_s3.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_MID_CHUNK_CHANGE_TEST_SVH
