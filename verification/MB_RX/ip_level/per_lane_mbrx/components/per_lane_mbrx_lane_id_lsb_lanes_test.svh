`ifndef PER_LANE_MBRX_LANE_ID_LSB_LANES_TEST_SVH
`define PER_LANE_MBRX_LANE_ID_LSB_LANES_TEST_SVH

class per_lane_mbrx_lane_id_lsb_lanes_test extends per_lane_mbrx_lane_id_test;
  `uvm_component_utils(per_lane_mbrx_lane_id_lsb_lanes_test)

  function new(string name = "per_lane_mbrx_lane_id_lsb_lanes_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    lane_id_seq.test_all_widths   = 1'b0;
    lane_id_seq.cfg_width_degrade = Least_Sig_Lanes;
  endfunction
endclass

`endif // PER_LANE_MBRX_LANE_ID_LSB_LANES_TEST_SVH
