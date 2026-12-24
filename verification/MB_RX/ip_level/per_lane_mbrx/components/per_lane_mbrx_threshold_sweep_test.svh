`ifndef PER_LANE_MBRX_THRESHOLD_SWEEP_TEST_SVH
`define PER_LANE_MBRX_THRESHOLD_SWEEP_TEST_SVH

class per_lane_mbrx_threshold_sweep_test extends per_lane_mbrx_base_test;
  `uvm_component_utils(per_lane_mbrx_threshold_sweep_test)

  function new(string name = "per_lane_mbrx_threshold_sweep_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    uvm_test::run_phase(phase);
    phase.raise_objection(this);
    rst_seq.start(env.agt.seqr);
    threshold_sweep_seq.start(env.agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

`endif // PER_LANE_MBRX_THRESHOLD_SWEEP_TEST_SVH
