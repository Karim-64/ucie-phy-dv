`ifndef PER_LANE_MBRX_B2B_TEST_SVH
`define PER_LANE_MBRX_B2B_TEST_SVH

class per_lane_mbrx_b2b_test extends per_lane_mbrx_base_test;
  `uvm_component_utils(per_lane_mbrx_b2b_test)

  function new(string name = "per_lane_mbrx_b2b_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    uvm_test::run_phase(phase);
    phase.raise_objection(this);
    rst_seq.start(env.agt.seqr);
    b2b_seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // PER_LANE_MBRX_B2B_TEST_SVH
