`ifndef SBTX_PATT_SHORTCUT_RESET_SKEW_TEST_SVH
`define SBTX_PATT_SHORTCUT_RESET_SKEW_TEST_SVH

// T03: Reset-Exit Skew Shortcut (IDLE -> Pattern_Detected)
class sbtx_patt_shortcut_reset_skew_test extends fsm_sbtx_base_test;
  `uvm_component_utils(sbtx_patt_shortcut_reset_skew_test)

  function new(string name = "sbtx_patt_shortcut_reset_skew_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    sbtx_patt_shortcut_reset_skew_seq seq;
    seq = sbtx_patt_shortcut_reset_skew_seq::type_id::create("seq");

    phase.raise_objection(this);
    `uvm_info(get_type_name(), "Running T03: sbtx_patt_shortcut_reset_skew_test", UVM_LOW)
    seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // SBTX_PATT_SHORTCUT_RESET_SKEW_TEST_SVH
