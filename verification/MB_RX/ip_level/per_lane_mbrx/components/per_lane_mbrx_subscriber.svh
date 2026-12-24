`ifndef PER_LANE_MBRX_SUBSCRIBER_SVH
`define PER_LANE_MBRX_SUBSCRIBER_SVH

class per_lane_mbrx_subscriber extends uvm_subscriber #(per_lane_mbrx_sequence_item);
  `uvm_component_utils(per_lane_mbrx_subscriber)

  // Handle to the transaction currently being sampled.
  per_lane_mbrx_sequence_item cov_tr;

  // ---------------------------------------------------------------------
  // Functional Coverage
  //
  // One coverpoint per interface signal, sampling its raw value with
  // default binning (auto_bin_max for multi-bit fields). This is
  // intentionally semantics-free: it does NOT know which combinations
  // matter for your DUT (e.g. "only sample address on a valid read").
  // Add `iff` gates and `cross` coverage by hand for anything that
  // needs DUT-specific context.
  // ---------------------------------------------------------------------
  covergroup per_lane_mbrx_cg;
    option.per_instance = 1;

    cp_RST_n: coverpoint cov_tr.RST_n;
    cp_Width_Degrade_Update: coverpoint cov_tr.Width_Degrade_Update;
    cp_Width_Degrade: coverpoint cov_tr.Width_Degrade {
      option.auto_bin_max = 16;
    }
    cp_LTSM_State: coverpoint cov_tr.LTSM_State;
    // Lanes_IDs is a NUM_LANES-element array; sample first and last element only.
    cp_Lanes_IDs_first: coverpoint cov_tr.Lanes_IDs[0] {
      option.auto_bin_max = 16;
    }
    cp_Lanes_IDs_last: coverpoint cov_tr.Lanes_IDs[NUM_LANES-1] {
      option.auto_bin_max = 16;
    }
    cp_LFSR_Pattern: coverpoint cov_tr.LFSR_Pattern {
      option.auto_bin_max = 16;
    }
    cp_Compare_ip: coverpoint cov_tr.Compare_ip {
      option.auto_bin_max = 16;
    }
    cp_Error_Threshold: coverpoint cov_tr.Error_Threshold {
      option.auto_bin_max = 16;
    }
    cp_Comparison_Type: coverpoint cov_tr.Comparison_Type;
    cp_Comparison_EN: coverpoint cov_tr.Comparison_EN;
    cp_Comparison_Done: coverpoint cov_tr.Comparison_Done;
    cp_Faulty_Lanes: coverpoint cov_tr.Faulty_Lanes {
      option.auto_bin_max = 16;
    }

    // TODO: Add iff-gated coverpoints and cross coverage specific to your DUT
    // (e.g. operation x address, data-pattern classification on valid transfers).
  endgroup : per_lane_mbrx_cg

  function new(string name = "per_lane_mbrx_subscriber", uvm_component parent = null);
    super.new(name, parent);
    per_lane_mbrx_cg = new();
  endfunction : new

  function void write(per_lane_mbrx_sequence_item t);
    if (t == null) begin
      `uvm_error("PER_LANE_MBRX_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;
    per_lane_mbrx_cg.sample();
  endfunction : write

endclass : per_lane_mbrx_subscriber

`endif // PER_LANE_MBRX_SUBSCRIBER_SVH
