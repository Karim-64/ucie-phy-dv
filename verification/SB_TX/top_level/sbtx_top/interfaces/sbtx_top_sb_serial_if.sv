interface sbtx_top_sb_serial_if #(
  parameter NC = 32,
  parameter FIFO_DEPTH = 64,
  parameter DATA_WIDTH = 64
) (
  input wire logic SBCLK
);
  wire logic SBTX_CLK;
  wire logic SBTX_DATA;

  clocking mon_cb @(posedge SBCLK);
    // signals sampled by the monitor
    input  SBTX_CLK;
    input  SBTX_DATA;
  endclocking
endinterface : sbtx_top_sb_serial_if
