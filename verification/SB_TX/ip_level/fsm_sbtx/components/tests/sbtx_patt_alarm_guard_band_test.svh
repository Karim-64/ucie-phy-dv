`ifndef SBTX_PATT_ALARM_GUARD_BAND_TEST_SVH
`define SBTX_PATT_ALARM_GUARD_BAND_TEST_SVH

// T07: patt_alarm 32-Cycle Guard Band & Early-Stop Recovery [Corner Case]
class sbtx_patt_alarm_guard_band_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_alarm_guard_band_test)

  function new(string name = "sbtx_patt_alarm_guard_band_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_alarm_guard_band_seq seq;
    seq = sbtx_patt_alarm_guard_band_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T07: sbtx_patt_alarm_guard_band_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_ALARM_GUARD_BAND_TEST_SVH
