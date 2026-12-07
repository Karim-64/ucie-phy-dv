`ifndef SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_TEST_SVH
`define SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_TEST_SVH

// T08: Patt_Recev Mid-64UI Burst, Mid-32UI Idle & Exact alarm_32 [Corner Case]
class sbtx_patt_recev_mid_active_and_alarm32_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_recev_mid_active_and_alarm32_test)

  function new(string name = "sbtx_patt_recev_mid_active_and_alarm32_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_recev_mid_active_and_alarm32_seq seq;
    seq = sbtx_patt_recev_mid_active_and_alarm32_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T08: sbtx_patt_recev_mid_active_and_alarm32_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_RECEV_MID_ACTIVE_AND_ALARM32_TEST_SVH
