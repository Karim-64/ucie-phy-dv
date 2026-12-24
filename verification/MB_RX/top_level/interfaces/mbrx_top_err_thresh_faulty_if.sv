`timescale 1ns/1ps

interface mbrx_top_err_thresh_faulty_if #(
  parameter int NUM_LANES              = 16,
  parameter int ERROR_THRESHOLD_LENGTH = 16
) (
  input wire logic LCLK
);

  wire logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold;
  wire logic [NUM_LANES-1:0]              faulty_lanes;

  clocking drv_cb @(posedge LCLK);
    output Error_Threshold;
  endclocking

  clocking mon_cb @(posedge LCLK);
    input Error_Threshold;
    input faulty_lanes;
  endclocking

endinterface : mbrx_top_err_thresh_faulty_if
