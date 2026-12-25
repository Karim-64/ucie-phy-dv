interface sbtx_top_ctrl_if #(
  parameter NC = 32,
  parameter FIFO_DEPTH = 64,
  parameter DATA_WIDTH = 64
) (
  input wire logic LCLK
);
  wire logic RST_n;
  wire logic [2:0] State;
  wire logic Send_Pattern;
  wire logic Progress_Stop;
  wire logic pl_cfg_crd;
  wire logic UIE;
  wire logic PHY_Resend_Req;
  wire logic Pattern_Done_Synch;
  wire logic Ser_Done;

  clocking drv_cb @(posedge LCLK);
    // signals driven by the driver
    output RST_n;
    output State;
    output Send_Pattern;
    output Progress_Stop;
  endclocking

  clocking mon_cb @(posedge LCLK);
    // signals sampled by the monitor
    input  RST_n;
    input  State;
    input  Send_Pattern;
    input  Progress_Stop;
    input  pl_cfg_crd;
    input  UIE;
    input  PHY_Resend_Req;
    input  Pattern_Done_Synch;
    input  Ser_Done;
  endclocking
endinterface : sbtx_top_ctrl_if
