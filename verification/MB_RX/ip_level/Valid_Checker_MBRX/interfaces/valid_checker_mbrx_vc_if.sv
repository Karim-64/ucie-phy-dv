interface valid_checker_mbrx_vc_if #(
  parameter FRAME_LENGTH = 8
) (
  input wire logic CLK
);

  import Universal_pkg::*;

  wire logic rst_n;
  LTSM_states ltsm_state;
  wire logic sampled_bit;
  wire logic valid_en;
  wire logic width_degrade_update;
  wire logic [WIDTH_DEGRADE_LENGTH-1:0] width_degrade;
  wire logic [ERROR_THRESHOLD_LENGTH-1:0] error_threshold;
  wire logic seq_done;
  wire logic detec_succ;
  wire logic valid_frame_error;
  wire logic chunk_error_free;
  wire logic chunk_errored;

  clocking drv_cb @(posedge CLK);
    // signals driven by the driver
    output rst_n;
    output ltsm_state;
    output sampled_bit;
    output valid_en;
    output width_degrade_update;
    output width_degrade;
    output error_threshold;
  endclocking

  clocking mon_cb @(posedge CLK);
    // signals sampled by the monitor
    input  rst_n;
    input  ltsm_state;
    input  sampled_bit;
    input  valid_en;
    input  width_degrade_update;
    input  width_degrade;
    input  error_threshold;
    input  seq_done;
    input  detec_succ;
    input  valid_frame_error;
    input  chunk_error_free;
    input  chunk_errored;
  endclocking
endinterface : valid_checker_mbrx_vc_if
