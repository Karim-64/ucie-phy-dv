`ifndef SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_TEST_SVH
`define SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_TEST_SVH

// T14: Send_Pattern Ignored Outside RESET_SBINIT (Negative Control)
class sbtx_send_pattern_ignored_non_sbinit_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_send_pattern_ignored_non_sbinit_test)

  function new(string name = "sbtx_send_pattern_ignored_non_sbinit_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_send_pattern_ignored_non_sbinit_seq seq;
    seq = sbtx_send_pattern_ignored_non_sbinit_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T14: sbtx_send_pattern_ignored_non_sbinit_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_SEND_PATTERN_IGNORED_NON_SBINIT_TEST_SVH
