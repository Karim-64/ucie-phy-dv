`ifndef SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_TEST_SVH
`define SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_TEST_SVH

// T15: Send_Pattern Deasserted Mid-SERIALIZE (No False Ser_Done) [Corner Case]
class sbtx_send_pattern_drop_mid_serialize_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_send_pattern_drop_mid_serialize_test)

  function new(string name = "sbtx_send_pattern_drop_mid_serialize_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_send_pattern_drop_mid_serialize_seq seq;
    seq = sbtx_send_pattern_drop_mid_serialize_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T15: sbtx_send_pattern_drop_mid_serialize_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_SEND_PATTERN_DROP_MID_SERIALIZE_TEST_SVH
