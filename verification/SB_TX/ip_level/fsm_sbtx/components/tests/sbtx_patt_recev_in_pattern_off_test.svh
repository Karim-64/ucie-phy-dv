`ifndef SBTX_PATT_RECEV_IN_PATTERN_OFF_TEST_SVH
`define SBTX_PATT_RECEV_IN_PATTERN_OFF_TEST_SVH

// T04: Pattern Detection During Pattern_Off Quiet Window [Corner Case]
class sbtx_patt_recev_in_pattern_off_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_recev_in_pattern_off_test)

  function new(string name = "sbtx_patt_recev_in_pattern_off_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_recev_in_pattern_off_seq seq;
    seq = sbtx_patt_recev_in_pattern_off_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T04: sbtx_patt_recev_in_pattern_off_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_RECEV_IN_PATTERN_OFF_TEST_SVH
