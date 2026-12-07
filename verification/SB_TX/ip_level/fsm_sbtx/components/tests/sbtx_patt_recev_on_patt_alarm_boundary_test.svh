`ifndef SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_TEST_SVH
`define SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_TEST_SVH

// T09: Patt_Recev Coincident with patt_alarm / Guard Band [Corner Case]
class sbtx_patt_recev_on_patt_alarm_boundary_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_recev_on_patt_alarm_boundary_test)

  function new(string name = "sbtx_patt_recev_on_patt_alarm_boundary_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_recev_on_patt_alarm_boundary_seq seq;
    seq = sbtx_patt_recev_on_patt_alarm_boundary_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T09: sbtx_patt_recev_on_patt_alarm_boundary_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_RECEV_ON_PATT_ALARM_BOUNDARY_TEST_SVH
