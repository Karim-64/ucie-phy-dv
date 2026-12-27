`ifndef SBTX_SBINIT_FULL_FLOW_TEST_SVH
`define SBTX_SBINIT_FULL_FLOW_TEST_SVH

// =============================================================================
// Test: sbtx_sbinit_full_flow_test (FLOW-01: 1.1, 1.2, 1.3, 1.4, 1.9)
// =============================================================================
// Thin test shell: selects sbtx_sbinit_full_flow_vseq via factory override and
// configures drain timeout. All orchestration lives in the virtual sequence.
// =============================================================================
class sbtx_sbinit_full_flow_test extends sbtx_top_base_test;
  `uvm_component_utils(sbtx_sbinit_full_flow_test)

  function new(string name = "sbtx_sbinit_full_flow_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    sbtx_top_vseq::type_id::set_type_override(sbtx_sbinit_full_flow_vseq::get_type());
    super.build_phase(phase);
  endfunction

  virtual function void configure_vseq(sbtx_top_vseq_cfg cfg);
    cfg.uirb_enable   = 1'b1;
    cfg.drain_timeout = 500us;
  endfunction
endclass

`endif // SBTX_SBINIT_FULL_FLOW_TEST_SVH
