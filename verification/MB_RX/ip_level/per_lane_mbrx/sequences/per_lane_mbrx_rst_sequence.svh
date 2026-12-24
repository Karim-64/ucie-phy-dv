`ifndef PER_LANE_MBRX_RST_SEQUENCE_SVH
`define PER_LANE_MBRX_RST_SEQUENCE_SVH

class per_lane_mbrx_rst_sequence extends per_lane_mbrx_base_sequence;
  `uvm_object_utils(per_lane_mbrx_rst_sequence)

  int unsigned rst_cycles = 1;

  function new(string name = "per_lane_mbrx_rst_sequence");
    super.new(name);
  endfunction

  virtual task body();
    // Assert active-low reset while randomizing all other inputs
    apply_reset(rst_cycles);
  endtask
endclass

`endif // PER_LANE_MBRX_RST_SEQUENCE_SVH
