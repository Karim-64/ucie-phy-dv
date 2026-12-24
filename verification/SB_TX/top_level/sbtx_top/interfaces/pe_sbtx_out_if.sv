interface pe_sbtx_out_if #(
  parameter DATA_WIDTH = 64
) (
  input wire logic                  clk,
  input wire logic                  fifo_wr,
  input wire logic [DATA_WIDTH-1:0] fifo_data,
  input wire logic                  data_marker,
  input wire logic                  d2d_phy_marker,
  input wire logic                  comp_marker
);

  clocking mon_cb @(posedge clk);
    input fifo_wr;
    input fifo_data;
    input data_marker;
    input d2d_phy_marker;
    input comp_marker;
  endclocking
endinterface : pe_sbtx_out_if
