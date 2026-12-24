`ifndef ALL_LANES_DESERIALIZERS_MBRX_SUBSCRIBER_SVH
`define ALL_LANES_DESERIALIZERS_MBRX_SUBSCRIBER_SVH

class all_lanes_deserializers_mbrx_subscriber extends uvm_subscriber #(all_lanes_deserializers_mbrx_sequence_item);
  `uvm_component_utils(all_lanes_deserializers_mbrx_subscriber)

  // Handle to the transaction currently being sampled.
  all_lanes_deserializers_mbrx_sequence_item cov_tr;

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
  covergroup all_lanes_deserializers_mbrx_cg;
    option.per_instance = 1;

    cp_RST_n: coverpoint cov_tr.RST_n;
    cp_Deserializer_EN1: coverpoint cov_tr.Deserializer_EN1;
    cp_Deserializer_EN2: coverpoint cov_tr.Deserializer_EN2;
    cp_Data_Lanes: coverpoint cov_tr.Data_Lanes {
      option.auto_bin_max = 16;
    }
    cp_All_Lanes: coverpoint cov_tr.All_Lanes {
      option.auto_bin_max = 16;
    }
    cross cp_RST_n,cp_Deserializer_EN1,cp_Deserializer_EN2;

    // TODO: Add iff-gated coverpoints and cross coverage specific to your DUT
    // (e.g. operation x address, data-pattern classification on valid transfers).
  endgroup : all_lanes_deserializers_mbrx_cg

  function new(string name = "all_lanes_deserializers_mbrx_subscriber", uvm_component parent = null);
    super.new(name, parent);
    all_lanes_deserializers_mbrx_cg = new();
  endfunction : new

  function void write(all_lanes_deserializers_mbrx_sequence_item t);
    if (t == null) begin
      `uvm_error("ALL_LANES_DESERIALIZERS_MBRX_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;
    all_lanes_deserializers_mbrx_cg.sample();
  endfunction : write

endclass : all_lanes_deserializers_mbrx_subscriber

`endif // ALL_LANES_DESERIALIZERS_MBRX_SUBSCRIBER_SVH
