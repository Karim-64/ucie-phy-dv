
`ifndef DATA_SYNC_RA_MBRX_SUBSCRIBER_SVH
`define DATA_SYNC_RA_MBRX_SUBSCRIBER_SVH

`uvm_analysis_imp_decl(_fast)
`uvm_analysis_imp_decl(_slow)

class data_sync_ra_mbrx_subscriber extends uvm_component;
  `uvm_component_utils(data_sync_ra_mbrx_subscriber)

  // Analysis implementation ports for the two monitors.
  uvm_analysis_imp_fast #(data_sync_ra_mbrx_sequence_item,
                          data_sync_ra_mbrx_subscriber) fast_analysis_export;

  uvm_analysis_imp_slow #(data_sync_ra_mbrx_sequence_item,
                          data_sync_ra_mbrx_subscriber) slow_analysis_export;

  data_sync_ra_mbrx_sequence_item fast_cov_tr;
  data_sync_ra_mbrx_sequence_item slow_cov_tr;


  // ---------------------------------------------------------------------
  // Fast Clock Domain Coverage
  // ---------------------------------------------------------------------
  covergroup fast_cg;
    option.per_instance = 1;

    cp_fast_reset: coverpoint fast_cov_tr.fast_reset;

    cp_Req_Src: coverpoint fast_cov_tr.Req_Src;

    cp_fast_data: coverpoint fast_cov_tr.fast_data {
      option.auto_bin_max = 16;
    }

    cross_fast_reset_req: cross cp_fast_reset, cp_Req_Src;

    // Cover data values when a request is asserted outside reset.
    cp_fast_data_on_req: coverpoint fast_cov_tr.fast_data
      iff (fast_cov_tr.fast_reset === 1'b1 &&
           fast_cov_tr.Req_Src    === 1'b1) {
      option.auto_bin_max = 16;
    }

  endgroup 


  // ---------------------------------------------------------------------
  // Slow Clock Domain Coverage
  // ---------------------------------------------------------------------
  covergroup slow_cg;
    option.per_instance = 1;

    cp_slow_reset: coverpoint slow_cov_tr.slow_reset;

    cp_Req_Syn: coverpoint slow_cov_tr.Req_Syn;

    cp_slow_data: coverpoint slow_cov_tr.slow_data {
      option.auto_bin_max = 16;
    }

    cross_slow_reset_req: cross cp_slow_reset, cp_Req_Syn {
      ignore_bins rst_low_req_high = binsof(cp_slow_reset) intersect {1'b0} &&
                                     binsof(cp_Req_Syn)    intersect {1'b1};
    }

    cp_slow_data_on_req: coverpoint slow_cov_tr.slow_data
      iff (slow_cov_tr.slow_reset === 1'b1 &&
           slow_cov_tr.Req_Syn    === 1'b1) {
      option.auto_bin_max = 16;
    }

  endgroup 


  function new(string name = "data_sync_ra_mbrx_subscriber",
               uvm_component parent = null);
    super.new(name, parent);

    fast_analysis_export = new("fast_analysis_export", this);
    slow_analysis_export = new("slow_analysis_export", this);

    fast_cg = new();
    slow_cg = new();
  endfunction : new


  // Receive samples from the fast-clock monitor.
  function void write_fast(data_sync_ra_mbrx_sequence_item t);
    if (t == null) begin
      `uvm_error("DATA_SYNC_RA_MBRX_COV",
                 "Received a null transaction from fast monitor")
      return;
    end

    fast_cov_tr = t;
    fast_cg.sample();
  endfunction : write_fast


  // Receive samples from the slow-clock monitor.
  function void write_slow(data_sync_ra_mbrx_sequence_item t);
    if (t == null) begin
      `uvm_error("DATA_SYNC_RA_MBRX_COV",
                 "Received a null transaction from slow monitor")
      return;
    end

    slow_cov_tr = t;
    slow_cg.sample();
  endfunction : write_slow

endclass : data_sync_ra_mbrx_subscriber

`endif // DATA_SYNC_RA_MBRX_SUBSCRIBER_SVH
