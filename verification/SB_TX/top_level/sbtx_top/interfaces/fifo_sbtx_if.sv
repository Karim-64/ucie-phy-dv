interface FIFO_SBTX_if #(
  parameter FIFO_WIDTH = 64,
  parameter FIFO_DEPTH = 64
) (input logic clk);
  wire logic rst_n;
  wire logic wr_en;
  wire logic rd_en;
  wire logic [FIFO_WIDTH-1:0] data_in;
  wire logic data_marker;
  wire logic reg_acc_marker;
  wire logic reg_acc_data_marker;
  wire logic comp_marker;
  wire logic req_resp_marker;

  wire logic [FIFO_WIDTH-1:0] data_out;
  wire logic data_marker_out;
  wire logic reg_acc_marker_out;
  wire logic reg_acc_data_marker_out;
  wire logic comp_marker_out;
  wire logic empty;
  wire logic rd_ack;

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
