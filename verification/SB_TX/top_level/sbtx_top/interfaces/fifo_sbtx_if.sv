interface FIFO_SBTX_if #(
  parameter FIFO_WIDTH = 64,
  parameter FIFO_DEPTH = 64
) (
  input wire logic                  clk,
  inout wire logic                  rst_n,
  inout wire logic                  wr_en,
  inout wire logic                  rd_en,
  inout wire logic [FIFO_WIDTH-1:0] data_in,
  inout wire logic                  data_marker,
  inout wire logic                  reg_acc_marker,
  inout wire logic                  reg_acc_data_marker,
  inout wire logic                  comp_marker,
  inout wire logic                  req_resp_marker,

  input wire logic [FIFO_WIDTH-1:0] data_out,
  input wire logic                  data_marker_out,
  input wire logic                  reg_acc_marker_out,
  input wire logic                  reg_acc_data_marker_out,
  input wire logic                  comp_marker_out,
  input wire logic                  empty,
  input wire logic                  rd_ack
);

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output rst_n;
    output wr_en;
    output rd_en;
    output data_in;
    output data_marker;
    output reg_acc_marker;
    output reg_acc_data_marker;
    output comp_marker;
    output req_resp_marker;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input data_out;
    input data_marker_out;
    input reg_acc_marker_out;
    input reg_acc_data_marker_out;
    input comp_marker_out;
    input empty;
    input rd_ack;
  endclocking
endinterface
