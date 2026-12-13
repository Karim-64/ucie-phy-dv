`ifndef BYTE_MAPPER_TEST_CONTROLLER_INTEGRATION_TEST_SVH
`define BYTE_MAPPER_TEST_CONTROLLER_INTEGRATION_TEST_SVH

// -----------------------------------------------------------------------------
// Test: Byte_Mapper_test_controller_integration_test
// V-plan BM-08_TC02 (Controller handshake, High):
//   Sequences: controller_handshake
// -----------------------------------------------------------------------------
class Byte_Mapper_test_controller_integration_test extends Byte_Mapper_base_test;
  `uvm_component_utils(Byte_Mapper_test_controller_integration_test)

  Byte_Mapper_seq_controller_handshake seq_s1;

  function new(string name = "Byte_Mapper_test_controller_integration_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_sequences();
    seq_s1 = Byte_Mapper_seq_controller_handshake::type_id::create("seq_s1");
    seq_s1.start(env.agt.seqr);
  endtask
endclass

`endif // BYTE_MAPPER_TEST_CONTROLLER_INTEGRATION_TEST_SVH
