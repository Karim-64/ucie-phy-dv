interface sbtx_top_sbrx_comp_if #(
  parameter NC = 32,
  parameter FIFO_DEPTH = 64,
  parameter DATA_WIDTH = 64
) (
  input wire logic LCLK
);
  wire logic Comp_Vld;
  wire logic [DATA_WIDTH-1:0] Completion_Message;

  clocking mon_cb @(posedge LCLK);
    // signals sampled by the monitor
    input  Comp_Vld;
    input  Completion_Message;
  endclocking
endinterface : sbtx_top_sbrx_comp_if
