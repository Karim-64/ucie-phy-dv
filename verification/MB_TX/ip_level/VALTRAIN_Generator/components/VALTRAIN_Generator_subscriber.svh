`ifndef VALTRAIN_GENERATOR_SUBSCRIBER_SVH
`define VALTRAIN_GENERATOR_SUBSCRIBER_SVH

class VALTRAIN_Generator_subscriber extends uvm_subscriber #(VALTRAIN_Generator_sequence_item);
  `uvm_component_utils(VALTRAIN_Generator_subscriber)

  // Handle to the transaction currently being sampled.
  VALTRAIN_Generator_sequence_item cov_tr;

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
  covergroup VALTRAIN_Generator_cg;
    option.per_instance = 1;

    cp_VALTRAIN_EN: coverpoint cov_tr.VALTRAIN_EN;
    cp_Valid: coverpoint cov_tr.Valid {
      bins valid_patttern = {8'b0000_1111};
      bins off_pattern    = {8'b0000_0000};
    }
    cp_VLD_SER_EN: coverpoint cov_tr.VLD_SER_EN;
    cp_Done_1: coverpoint cov_tr.Done_1;


  endgroup : VALTRAIN_Generator_cg

  function new(string name = "VALTRAIN_Generator_subscriber", uvm_component parent = null);
    super.new(name, parent);
    VALTRAIN_Generator_cg = new();
  endfunction : new

  function void write(VALTRAIN_Generator_sequence_item t);
    if (t == null) begin
      `uvm_error("VALTRAIN_GENERATOR_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;
    VALTRAIN_Generator_cg.sample();
  endfunction : write

endclass : VALTRAIN_Generator_subscriber

`endif // VALTRAIN_GENERATOR_SUBSCRIBER_SVH
