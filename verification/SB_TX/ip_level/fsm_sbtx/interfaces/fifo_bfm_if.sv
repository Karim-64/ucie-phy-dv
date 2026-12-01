`timescale 1ns/1ps
interface fifo_bfm_if (input logic CLK);
  logic fifo_wr;
  logic data_marker_in;

  clocking drv_cb @(posedge CLK);
    output fifo_wr;
    output data_marker_in;
  endclocking

  clocking mon_cb @(posedge CLK);
    input fifo_wr;
    input data_marker_in;
  endclocking
endinterface
