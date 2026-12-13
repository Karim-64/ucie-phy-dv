`timescale 1ns/1ps

`ifndef ASYNC_FIFO_MBRX_IF_SV
`define ASYNC_FIFO_MBRX_IF_SV

//=============================================================================
// async_fifo_mbrx_if
// UVM virtual interface for the MB_RX asynchronous FIFO (Async_fifo_MBRX).
//
//   Write domain : i_w_clk / i_w_rstn (active-low)
//   Read  domain : i_r_clk / i_r_rstn (active-low)
//   Write word   : W_D_SIZE bits (128 = 16 bytes)
//   Read chunk   : R_D_SIZE_Bytes bytes (64 = four 16-byte words)
//
// The interface carries exactly the DUT pins; the drivers/monitors own the
// reset values so that a test can assert each side independently.
//=============================================================================
interface async_fifo_mbrx_if #(
    parameter int W_D_SIZE       = 128,   // write word width in bits
    parameter int R_D_SIZE_Bytes = 64     // read chunk width in bytes
)(
    input logic i_w_clk,                  // write clock
    input logic i_r_clk                   // read clock
);

    //------------------------------------------------------------------
    // Write domain (reset/control default to the safe idle state)
    //------------------------------------------------------------------
    logic                          i_w_rstn = 1'b0;   // active-low write reset
    logic                          i_w_inc  = 1'b0;   // write request
    logic [W_D_SIZE-1:0]           i_w_data = '0;      // write word
    logic                          o_full;             // full flag

    //------------------------------------------------------------------
    // Read domain (reset/control default to the safe idle state)
    //------------------------------------------------------------------
    logic                          i_r_rstn = 1'b0;   // active-low read reset
    logic                          i_r_inc  = 1'b0;   // read/pop request
    logic [R_D_SIZE_Bytes-1:0][7:0] o_r_data;          // head chunk
    logic                          o_empty;            // empty flag

    //------------------------------------------------------------------
    // Write driver clocking block (drive on posedge, sample on posedge)
    //------------------------------------------------------------------
    clocking wr_drv_cb @(posedge i_w_clk);
        default input #1step output #0;
        output i_w_rstn;
        output i_w_inc;
        output i_w_data;
    endclocking

    //------------------------------------------------------------------
    // Write monitor clocking block
    //------------------------------------------------------------------
    clocking wr_mon_cb @(posedge i_w_clk);
        input i_w_rstn;
        input i_w_inc;
        input i_w_data;
        input o_full;
    endclocking

    //------------------------------------------------------------------
    // Read driver clocking block
    //------------------------------------------------------------------
    clocking rd_drv_cb @(posedge i_r_clk);
        default input #1step output #0;
        output i_r_rstn;
        output i_r_inc;
    endclocking

    //------------------------------------------------------------------
    // Read monitor clocking block
    //------------------------------------------------------------------
    clocking rd_mon_cb @(posedge i_r_clk);
        input i_r_rstn;
        input i_r_inc;
        input o_r_data;
        input o_empty;
    endclocking

endinterface

`endif // ASYNC_FIFO_MBRX_IF_SV
