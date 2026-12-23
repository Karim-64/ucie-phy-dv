interface sbtx_top_sbrx_if #(
  parameter NC = 32,
  parameter FIFO_DEPTH = 64,
  parameter DATA_WIDTH = 64
) (
  input wire logic SBCLK
);
  wire logic SB_RST_n;
  wire logic Pattern_Detected;
  wire logic Pattern_Done;

  clocking drv_cb @(posedge SBCLK);
    // signals driven by the driver
    output SB_RST_n;
    output Pattern_Detected;
  endclocking

  clocking mon_cb @(posedge SBCLK);
    // signals sampled by the monitor
    input  SB_RST_n;
    input  Pattern_Detected;
    input  Pattern_Done;
  endclocking
endinterface : sbtx_top_sbrx_if
