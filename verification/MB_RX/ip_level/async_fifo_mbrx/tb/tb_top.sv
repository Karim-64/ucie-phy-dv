`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import async_fifo_mbrx_pkg::*;

  // Write clock (i_w_clk) and read clock (i_r_clk): asynchronous, equal period
  // by default. Change the ratio / phase here (or via plusargs below) for the
  // CDC reruns.
  bit i_w_clk;
  bit i_r_clk;

  real wclk_half   = 1.0;
  real rclk_half   = 1.0;
  real rclk_phase  = 0.0;

  initial begin
    void'($value$plusargs("W_HALF_NS=%f", wclk_half));
    void'($value$plusargs("R_HALF_NS=%f", rclk_half));
    void'($value$plusargs("R_PHASE_NS=%f", rclk_phase));
    fork
      begin
        i_w_clk = 0;
        forever #(wclk_half) i_w_clk = ~i_w_clk;
      end
      begin
        i_r_clk = 0;
        #(rclk_phase);
        forever #(rclk_half) i_r_clk = ~i_r_clk;
      end
    join_none
  end

  // Interface instantiation
  async_fifo_mbrx_if #(
    .W_D_SIZE       (W_D_SIZE),
    .R_D_SIZE_Bytes (R_D_SIZE_Bytes)
  ) async_fifo_mbrx_if_inst (
    .i_w_clk (i_w_clk),
    .i_r_clk (i_r_clk)
  );

  // DUT instantiation (MB_RX asynchronous FIFO)
  Async_fifo_MBRX #(
    .W_D_SIZE       (W_D_SIZE),
    .F_DEPTH        (F_DEPTH),
    .R_D_SIZE_Bytes (R_D_SIZE_Bytes),
    .P_SIZE         (P_SIZE)
  ) dut (
    .i_w_clk   (async_fifo_mbrx_if_inst.i_w_clk),
    .i_w_rstn  (async_fifo_mbrx_if_inst.i_w_rstn),
    .i_w_inc   (async_fifo_mbrx_if_inst.i_w_inc),
    .i_w_data  (async_fifo_mbrx_if_inst.i_w_data),
    .i_r_clk   (async_fifo_mbrx_if_inst.i_r_clk),
    .i_r_rstn  (async_fifo_mbrx_if_inst.i_r_rstn),
    .i_r_inc   (async_fifo_mbrx_if_inst.i_r_inc),
    .o_r_data  (async_fifo_mbrx_if_inst.o_r_data),
    .o_full    (async_fifo_mbrx_if_inst.o_full),
    .o_empty   (async_fifo_mbrx_if_inst.o_empty)
  );

  // Bind assertions to the DUT (internal names from Async_FIFO_MBRX.sv)
  bind Async_fifo_MBRX
    async_fifo_mbrx_assertions #(
      .W_D_SIZE       (W_D_SIZE),
      .R_D_SIZE_Bytes (R_D_SIZE_Bytes),
      .F_DEPTH        (F_DEPTH),
      .P_SIZE         (P_SIZE)
    ) u_async_fifo_mbrx_sva (
      .i_w_clk     (i_w_clk),
      .i_w_rstn    (i_w_rstn),
      .i_w_inc     (i_w_inc),
      .i_w_data    (i_w_data),
      .i_r_clk     (i_r_clk),
      .i_r_rstn    (i_r_rstn),
      .i_r_inc     (i_r_inc),
      .o_r_data    (o_r_data),
      .o_full      (o_full),
      .o_empty     (o_empty),
      .w_addr      (w_addr),
      .r_addr      (r_addr),
      .gray_w_ptr  (gray_w_ptr),
      .gray_rd_ptr (gray_rd_ptr),
      .w2r_ptr     (w2r_ptr),
      .r2w_ptr     (r2w_ptr)
    );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual async_fifo_mbrx_if#(W_D_SIZE, R_D_SIZE_Bytes))::set(
        null, "uvm_test_top", "ASYNC_FIFO_MBRX_VIF", async_fifo_mbrx_if_inst);
    run_test();
  end
endmodule
