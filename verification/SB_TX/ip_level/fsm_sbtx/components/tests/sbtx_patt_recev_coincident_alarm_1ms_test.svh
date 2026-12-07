`ifndef SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_TEST_SVH
`define SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_TEST_SVH

// T10: Patt_Recev Coincident with alarm_1ms & 8th Timeout Edge [Corner Case]
class sbtx_patt_recev_coincident_alarm_1ms_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_recev_coincident_alarm_1ms_test)

  function new(string name = "sbtx_patt_recev_coincident_alarm_1ms_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_recev_coincident_alarm_1ms_seq seq;
    seq = sbtx_patt_recev_coincident_alarm_1ms_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T10: sbtx_patt_recev_coincident_alarm_1ms_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_RECEV_COINCIDENT_ALARM_1MS_TEST_SVH
