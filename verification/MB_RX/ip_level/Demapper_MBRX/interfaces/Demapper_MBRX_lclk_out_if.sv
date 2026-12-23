interface Demapper_MBRX_lclk_out_if #(
  parameter W_D_SIZE = 128,
  parameter R_D_SIZE_Bytes = 64
) (
  input wire logic LCLK
);
  import Universal_pkg::*;

  wire logic l_rst_n;
  wire logic mb_rx_done;
  wire logic [R_D_SIZE_Bytes-1:0][7:0] pl_data;
  wire logic pl_valid;
  wire logic pl_error;
  wire logic o_empty;

  clocking drv_cb @(posedge LCLK);
    // signals driven by the LCLK driver
    output l_rst_n;
  endclocking

  clocking mon_cb @(posedge LCLK);
    // signals sampled by the monitor
    input  l_rst_n;
    input  mb_rx_done;
    input  pl_data;
    input  pl_valid;
    input  pl_error;
    input  o_empty;
  endclocking
endinterface : Demapper_MBRX_lclk_out_if
