`ifndef CREDITS_HANDLER_SBTX_SUBSCRIBER_SVH
`define CREDITS_HANDLER_SBTX_SUBSCRIBER_SVH

class Credits_Handler_SBTX_subscriber extends uvm_subscriber #(Credits_Handler_SBTX_sequence_item);
  `uvm_component_utils(Credits_Handler_SBTX_subscriber)

  // Handle to the transaction currently being sampled.
  Credits_Handler_SBTX_sequence_item cov_tr;

  // ---------------------------------------------------------------------
  // Covergroup 1: Reset & Mid-Drain Reset (rst_sequence, mid_drain_rst_sequence)
  // ---------------------------------------------------------------------
  covergroup cg_credits_reset;
    option.per_instance = 1;

    cp_rst_n: coverpoint cov_tr.rst_n {
      bins rst_active     = {1'b0};
      bins rst_deasserted = {1'b1};
      bins rst_assert     = (1'b1 => 1'b0);
      bins rst_release    = (1'b0 => 1'b1);
    }

    cp_rst_during_drain: coverpoint {cov_tr.rst_n, cov_tr.pl_cfg_crd} {
      bins rst_while_idle = (2'b10 => 2'b00);
      bins rst_mid_drain  = (2'b11 => 2'b00);
    }
  endgroup : cg_credits_reset

  // ---------------------------------------------------------------------
  // Covergroup 2: Credit Sources, Combinations, Idle & Back-to-Back Bursts
  // (combinations_sequence, 3_idle_sequence, back_to_back_sequence, random_sequence)
  // ---------------------------------------------------------------------
  covergroup cg_credits_sources;
    option.per_instance = 1;

    cp_credit_sources: coverpoint {cov_tr.comp_sent,
                                   cov_tr.credit,
                                   cov_tr.UIE,
                                   (cov_tr.D2D_phy_marker && !cov_tr.data_marker && !cov_tr.comp_marker)} iff (cov_tr.rst_n) {
      bins no_credits     = {4'b0000};
      // Single credit sources
      bins comp_only      = {4'b1000};
      bins credit_only    = {4'b0100};
      bins uie_only       = {4'b0010};
      bins d2d_only       = {4'b0001};
      // 2 simultaneous credit sources
      bins comp_and_d2d   = {4'b1001};
      bins comp_and_uie   = {4'b1010};
      bins credit_and_uie = {4'b0110};
      bins uie_and_d2d    = {4'b0011};
      bins credit_and_d2d = {4'b0101};
      // 3 simultaneous credit sources
      bins comp_uie_d2d   = {4'b1011};
      bins credit_uie_d2d = {4'b0111};
      // Mutually exclusive decoder outputs (comp_sent && credit)
      ignore_bins comp_and_credit = {4'b1100, 4'b1101, 4'b1110, 4'b1111};
    }

    cp_idle_stretch: coverpoint (!cov_tr.comp_sent &&
                                 !cov_tr.credit &&
                                 !cov_tr.UIE &&
                                 !(cov_tr.D2D_phy_marker && !cov_tr.data_marker && !cov_tr.comp_marker)) iff (cov_tr.rst_n) {
      bins idle_single        = {1'b1};
      bins idle_3_consecutive = (1'b1 => 1'b1 => 1'b1);
    }

    cp_back_to_back_burst: coverpoint (cov_tr.comp_sent ||
                                       cov_tr.credit ||
                                       cov_tr.UIE ||
                                       (cov_tr.D2D_phy_marker && !cov_tr.data_marker && !cov_tr.comp_marker)) iff (cov_tr.rst_n) {
      bins b2b_credit_burst = (1'b1 => 1'b1);
    }
  endgroup : cg_credits_sources

  // ---------------------------------------------------------------------
  // Covergroup 3: Protocol Rules & Drain Behavior
  // (protocol_sequence, concurrent_burst_and_drain_sequence, random_sequence)
  // ---------------------------------------------------------------------
  covergroup cg_credits_protocol;
    option.per_instance = 1;

    cp_d2d_markers: coverpoint {cov_tr.D2D_phy_marker, cov_tr.data_marker, cov_tr.comp_marker} iff (cov_tr.rst_n) {
      bins d2d_credit_hdr   = {3'b100};
      bins d2d_data_masked  = {3'b110};
      bins d2d_comp_masked  = {3'b101};
      bins d2d_128b_msg_seq = (3'b100 => 3'b110 => 3'b101);
    }

    cp_comp_sent_edge: coverpoint cov_tr.comp_sent iff (cov_tr.rst_n) {
      bins comp_sent_rise = (1'b0 => 1'b1);
      bins comp_sent_held = (1'b1 => 1'b1);
      bins comp_sent_fall = (1'b1 => 1'b0);
    }

    cp_pl_cfg_crd: coverpoint cov_tr.pl_cfg_crd {
      bins crd_low  = {1'b0};
      bins crd_high = {1'b1};
      bins crd_rise = (1'b0 => 1'b1);
      bins crd_fall = (1'b1 => 1'b0);
      bins crd_b2b  = (1'b1 => 1'b1);
    }

    cp_drain_state: coverpoint {(cov_tr.comp_sent ||
                                 cov_tr.credit ||
                                 cov_tr.UIE ||
                                 (cov_tr.D2D_phy_marker && !cov_tr.data_marker && !cov_tr.comp_marker)),
                                cov_tr.pl_cfg_crd} iff (cov_tr.rst_n) {
      bins idle_no_drain          = {2'b00};
      bins saved_credit_drain     = {2'b01};
      bins active_input_crd_low   = {2'b10};
      bins active_input_crd_high  = {2'b11};
    }
  endgroup : cg_credits_protocol

  function new(string name = "Credits_Handler_SBTX_subscriber", uvm_component parent = null);
    super.new(name, parent);
    cg_credits_reset    = new();
    cg_credits_sources  = new();
    cg_credits_protocol = new();
  endfunction : new

  function void write(Credits_Handler_SBTX_sequence_item t);
    if (t == null) begin
      `uvm_error("CREDITS_HANDLER_SBTX_COV", "Received a null transaction")
      return;
    end
    cov_tr = t;
    cg_credits_reset.sample();
    cg_credits_sources.sample();
    cg_credits_protocol.sample();
  endfunction : write

endclass : Credits_Handler_SBTX_subscriber

`endif // CREDITS_HANDLER_SBTX_SUBSCRIBER_SVH
