`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import async_fifo_sbrx_pkg::*;

  bit sb_clk;

  // Clock generator
  initial begin
    sb_clk = 0;
    forever begin
      #1 sb_clk = ~sb_clk;
    end
  end

  bit lclk;
  initial begin
  lclk = 0;
  forever #1 lclk = ~lclk;
  end

// bit sb_clk = 0;
// bit lclk   = 0;

// real sb_half  = 1.0;
// real rd_half  = 4.0;
// real rd_phase = 1.001;

// // Write clock
// initial begin
//     void'($value$plusargs("SB_HALF_NS=%f", sb_half));

//     forever #(sb_half) sb_clk = ~sb_clk;
// end

// // Read clock
// initial begin
//     void'($value$plusargs("RD_HALF_NS=%f", rd_half));
//     void'($value$plusargs("RD_PHASE_NS=%f", rd_phase));

//     #(rd_phase);

//     forever #(rd_half) lclk = ~lclk;
// end


  // Interface instantiation
  async_fifo_sbrx_if #(.DATA_WIDTH(DATA_WIDTH))
      async_fifo_sbrx_if_inst (.sb_clk(sb_clk),
                                .lclk(lclk));

  // DUT instantiation (Async_fifo_SBTX)
  Async_fifo_SBTX #(
    .DATA_SIZE(DATA_WIDTH),
    .F_DEPTH(F_DEPTH),
    .P_SIZE(P_SIZE)
  ) dut (
    .i_w_clk         (sb_clk),
    .i_w_rstn        (async_fifo_sbrx_if_inst.sb_sys_rst),
    .i_w_inc         (async_fifo_sbrx_if_inst.async_fifo_wr_en),
    .i_r_clk         (async_fifo_sbrx_if_inst.lclk),
    .i_r_rstn        (async_fifo_sbrx_if_inst.sys_rst),
    .i_r_inc         (async_fifo_sbrx_if_inst.async_fifo_rd_en),
    .i_w_data        (async_fifo_sbrx_if_inst.async_fifo_data_in),
    .i_Data_Marker   (async_fifo_sbrx_if_inst.i_Data_Marker),
    .i_D2D_PHY_Marker(async_fifo_sbrx_if_inst.i_D2D_PHY_Marker),
    .i_Comp_Marker   (async_fifo_sbrx_if_inst.i_Comp_Marker),
    .o_r_data        (async_fifo_sbrx_if_inst.async_fifo_data_out),
    .o_Data_Marker   (async_fifo_sbrx_if_inst.o_Data_Marker),
    .o_D2D_PHY_Marker(async_fifo_sbrx_if_inst.o_D2D_PHY_Marker),
    .o_Comp_Marker   (async_fifo_sbrx_if_inst.o_Comp_Marker),
    .o_full          (async_fifo_sbrx_if_inst.async_fifo_full),
    .o_empty         (async_fifo_sbrx_if_inst.async_fifo_empty)
  );

  // Bind black-box (pin-only) assertions to DUT
  bind Async_fifo_SBTX
    async_fifo_sbtx_assertions #(
      .DATA_SIZE(DATA_SIZE)
    ) u_async_fifo_sbtx_sva (
      .i_w_clk         (i_w_clk),
      .i_w_rstn        (i_w_rstn),
      .i_w_inc         (i_w_inc),
      .i_w_data        (i_w_data),
      .i_Data_Marker   (i_Data_Marker),
      .i_D2D_PHY_Marker(i_D2D_PHY_Marker),
      .i_Comp_Marker   (i_Comp_Marker),
      .o_full          (o_full),
      .i_r_clk         (i_r_clk),
      .i_r_rstn        (i_r_rstn),
      .i_r_inc         (i_r_inc),
      .o_r_data        (o_r_data),
      .o_Data_Marker   (o_Data_Marker),
      .o_D2D_PHY_Marker(o_D2D_PHY_Marker),
      .o_Comp_Marker   (o_Comp_Marker),
      .o_empty         (o_empty)
    );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual async_fifo_sbrx_if#(DATA_WIDTH))::set(
        null, "uvm_test_top", "ASYNC_FIFO_SBRX_VIF", async_fifo_sbrx_if_inst);
    run_test();
  end
endmodule
