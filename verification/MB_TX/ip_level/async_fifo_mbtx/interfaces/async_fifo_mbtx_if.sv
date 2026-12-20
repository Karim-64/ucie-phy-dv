`timescale 1ns/1ps

`ifndef ASYNC_FIFO_MBTX_IF_SV
`define ASYNC_FIFO_MBTX_IF_SV

//=============================================================================
// async_fifo_mbtx_if
// UVM virtual interface for the MB-TX asynchronous FIFO.
//   Write domain : lclk   / lclk_RST (active-low)
//   Read  domain : MB_CLK / rst_n    (active-low)
//   Word         : DATA_WIDTH bytes -> [DATA_WIDTH-1:0][7:0]
//=============================================================================
interface async_fifo_mbtx_if #(
    parameter DATA_WIDTH = 64
)(
    input logic lclk,     // Write clock
    input logic MB_CLK    // Read clock
);

    //------------------------------------------------------------------
    // Write domain (reset/control default to the safe idle state)
    //------------------------------------------------------------------
    logic                          lclk_RST = 1'b0;   // active-low write reset
    logic                          lp_valid = 1'b0;
    logic                          lp_irdy  = 1'b0;
    logic                          wr_en    = 1'b0;
    logic [DATA_WIDTH-1:0][7:0]    lp_data  = '0;
    logic                          FULL;

    //------------------------------------------------------------------
    // Read domain (reset/control default to the safe idle state)
    //------------------------------------------------------------------
    logic                          rst_n    = 1'b0;   // active-low read reset
    logic                          RD_EN    = 1'b0;
    logic [DATA_WIDTH-1:0][7:0]    lp_data_Synch;
    logic                          EMPTY;

    //------------------------------------------------------------------
    // Write driver clocking block (drive on negedge, sample on posedge)
    //------------------------------------------------------------------
    clocking wr_drv_cb @(posedge lclk);
        default input #1step output #0;
        output lclk_RST;
        output lp_valid;
        output lp_irdy;
        output wr_en;
        output lp_data;
    endclocking

    //------------------------------------------------------------------
    // Write monitor clocking block
    //------------------------------------------------------------------
    clocking wr_mon_cb @(posedge lclk);
        input lclk_RST;
        input lp_valid;
        input lp_irdy;
        input wr_en;
        input lp_data;
        input FULL;
    endclocking

    //------------------------------------------------------------------
    // Read driver clocking block
    //------------------------------------------------------------------
    clocking rd_drv_cb @(posedge MB_CLK);
        default input #1step output #0;
        output rst_n;
        output RD_EN;
    endclocking

    //------------------------------------------------------------------
    // Read monitor clocking block
    //------------------------------------------------------------------
    clocking rd_mon_cb @(posedge MB_CLK);
        input rst_n;
        input RD_EN;
        input EMPTY;
        input lp_data_Synch;
    endclocking

endinterface

`endif // ASYNC_FIFO_MBTX_IF_SV
