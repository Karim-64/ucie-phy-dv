`ifndef BYTE_MAPPER_TEST_IDLE_AND_START_TEST_SVH
`define BYTE_MAPPER_TEST_IDLE_AND_START_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_idle_and_start_test
// V-plan BM-01_TC01 (Idle outputs, input hygiene & power-up, Very High):
//   Sequences: idle_outputs, power_up
// -----------------------------------------------------------------------------
class Byte_Mapper_test_idle_and_start_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_idle_and_start_test)

  Byte_Mapper_seq_idle_outputs seq_s1;
  Byte_Mapper_seq_power_up     seq_s2;

  function new(string name = "Byte_Mapper_test_idle_and_start_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_idle_outputs::type_id::create("seq_s1");
    seq_s2 = Byte_Mapper_seq_power_up::type_id::create("seq_s2");
    seq_s1.start(env.agt.seqr);
    seq_s2.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_IDLE_AND_START_TEST_SVH
