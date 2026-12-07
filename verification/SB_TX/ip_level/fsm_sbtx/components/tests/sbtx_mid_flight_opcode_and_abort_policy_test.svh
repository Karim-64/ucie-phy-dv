`ifndef SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_TEST_SVH
`define SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_TEST_SVH

// T16: Mid-Flight OPCODE Change & Mid-Alternation Send_Pattern Drop [Corner Case]
class sbtx_mid_flight_opcode_and_abort_policy_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_mid_flight_opcode_and_abort_policy_test)

  function new(string name = "sbtx_mid_flight_opcode_and_abort_policy_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_mid_flight_opcode_and_abort_policy_seq seq;
    seq = sbtx_mid_flight_opcode_and_abort_policy_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T16: sbtx_mid_flight_opcode_and_abort_policy_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_MID_FLIGHT_OPCODE_AND_ABORT_POLICY_TEST_SVH
