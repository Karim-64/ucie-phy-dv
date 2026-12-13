`ifndef BYTE_MAPPER_TEST_CONTROL_SIGNALS_TEST_SVH
`define BYTE_MAPPER_TEST_CONTROL_SIGNALS_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_control_signals_test
// V-plan BM-05_TC01 (Valid, enables, Done_2, timing, chunk duration & post-chunk idle, Very High):
//   Sequences: chunk_control_signals
// -----------------------------------------------------------------------------
class Byte_Mapper_test_control_signals_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_control_signals_test)

  Byte_Mapper_seq_chunk_control_signals seq_s1;

  function new(string name = "Byte_Mapper_test_control_signals_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_chunk_control_signals::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_CONTROL_SIGNALS_TEST_SVH
