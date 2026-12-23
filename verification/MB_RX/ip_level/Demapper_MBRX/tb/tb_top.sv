`timescale 1ns/1ps
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import Demapper_MBRX_pkg::*;
  import Universal_pkg::*;

  bit CLK;
  bit LCLK;

  // Clock generator
  initial begin
    CLK = 0;
    forever begin
      #2 CLK = ~CLK;
    end
  end

  initial begin
    LCLK = 0;
    forever begin
      #5 LCLK = ~LCLK;
    end
  end

  // Interface instantiations (one per agent)
  Demapper_MBRX_mb_in_if #(.W_D_SIZE(W_D_SIZE), .R_D_SIZE_Bytes(R_D_SIZE_Bytes)) mb_if (.CLK(CLK));
  Demapper_MBRX_lclk_out_if #(.W_D_SIZE(W_D_SIZE), .R_D_SIZE_Bytes(R_D_SIZE_Bytes)) lclk_if (.LCLK(LCLK));

  async_fifo_mbrx_if #(.W_D_SIZE(W_D_SIZE), .R_D_SIZE_Bytes(R_D_SIZE_Bytes)) fifo_if (.i_w_clk(CLK), .i_r_clk(LCLK));
  Timer_MBRX_if #(.NO_OF_CYCLES(NO_OF_CYCLES)) timer_if (.clk(CLK));
  wr_control_if #(.W_D_SIZE(W_D_SIZE), .WIDTH_DEGRADE_LENGTH(WIDTH_DEGRADE_LENGTH)) wr_if (.CLK(CLK));
  toggle_synchronizer_fast_if sync0_fast_if (.fast_clk(CLK));
  toggle_synchronizer_slow_if sync0_slow_if (.slow_clk(LCLK));
  toggle_synchronizer_fast_if sync1_fast_if (.fast_clk(CLK));
  toggle_synchronizer_slow_if sync1_slow_if (.slow_clk(LCLK));
  toggle_synchronizer_fast_if sync2_fast_if (.fast_clk(CLK));
  toggle_synchronizer_slow_if sync2_slow_if (.slow_clk(LCLK));

  // DUT instantiation
  Demapper_MBRX #(
    .W_D_SIZE(W_D_SIZE),
    .R_D_SIZE_Bytes(R_D_SIZE_Bytes)
  ) dut (
    .CLK(CLK),
    .LCLK(LCLK),
    .R_RST_n(mb_if.r_rst_n),
    .L_RST_n(lclk_if.l_rst_n),
    .Ip_Bytes(mb_if.ip_bytes),
    .Valid_Detected(mb_if.valid_detected),
    .width_degrade_update(mb_if.width_degrade_update),
    .Width_Degrade_reg(mb_if.width_degrade),
    .Valid_Frame_Error(mb_if.valid_frame_err),
    .Dete_Succ(mb_if.dete_succ),
    .Deser_Done(mb_if.deser_done),
    .LTSM_State(mb_if.ltsm_state),
    .o_full(mb_if.o_full),
    .MB_RX_Done(lclk_if.mb_rx_done),
    .pl_data(lclk_if.pl_data),
    .pl_valid(lclk_if.pl_valid),
    .pl_error(lclk_if.pl_error),
    .o_empty(lclk_if.o_empty)
  );

  assign fifo_if.i_w_rstn = dut.R_RST_n;
  assign fifo_if.i_w_inc  = dut.WR_EN;
  assign fifo_if.i_w_data = dut.WR_DATA;
  assign fifo_if.o_full   = dut.o_full;
  assign fifo_if.i_r_rstn = dut.L_RST_n;
  assign fifo_if.i_r_inc  = dut.pl_valid;
  assign fifo_if.o_r_data = dut.pl_data;
  assign fifo_if.o_empty  = dut.o_empty;

  assign timer_if.rst_n = dut.R_RST_n;
  assign timer_if.start = dut.Valid_Frame_Error | dut.Dete_Succ;
  assign timer_if.alarm = dut.alarm;

  assign wr_if.R_RST_n              = dut.R_RST_n;
  assign wr_if.Ip_Bytes             = dut.Ip_Bytes;
  assign wr_if.EN                   = dut.Control_Module_EN;
  assign wr_if.Deser_Done           = dut.Deser_Done;
  assign wr_if.Width_Degrade        = dut.Width_Degrade_reg;
  assign wr_if.Width_Degrade_Update = dut.width_degrade_update;
  assign wr_if.WR_EN                = dut.WR_EN;
  assign wr_if.WR_DATA              = dut.WR_DATA;

  assign sync0_fast_if.f_rst_n   = dut.R_RST_n;
  assign sync0_fast_if.event_in  = dut.event_in;
  assign sync0_slow_if.s_rst_n   = dut.L_RST_n;
  assign sync0_slow_if.event_out = dut.MB_RX_Done;

  assign sync1_fast_if.f_rst_n   = dut.R_RST_n;
  assign sync1_fast_if.event_in  = dut.Valid_Frame_Error;
  assign sync1_slow_if.s_rst_n   = dut.L_RST_n;
  assign sync1_slow_if.event_out = dut.Valid_Frame_Error_SYNC;

  assign sync2_fast_if.f_rst_n   = dut.R_RST_n;
  assign sync2_fast_if.event_in  = dut.Dete_Succ;
  assign sync2_slow_if.s_rst_n   = dut.L_RST_n;
  assign sync2_slow_if.event_out = dut.Dete_Succ_SYNC;

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual Demapper_MBRX_mb_in_if#(W_D_SIZE, R_D_SIZE_Bytes))::set(
        null, "uvm_test_top", "DEMAPPER_MBRX_MB_VIF", mb_if);
    uvm_config_db#(virtual Demapper_MBRX_lclk_out_if#(W_D_SIZE, R_D_SIZE_Bytes))::set(
        null, "uvm_test_top", "DEMAPPER_MBRX_LCLK_VIF", lclk_if);
    uvm_config_db#(virtual async_fifo_mbrx_if#(W_D_SIZE, R_D_SIZE_Bytes))::set(
        null, "uvm_test_top.env", "ASYNC_FIFO_MBRX_VIF", fifo_if);
    uvm_config_db#(virtual Timer_MBRX_if#(NO_OF_CYCLES))::set(
        null, "uvm_test_top.env", "TIMER_MBRX_VIF", timer_if);
    uvm_config_db#(virtual wr_control_if#(W_D_SIZE, WIDTH_DEGRADE_LENGTH))::set(
        null, "uvm_test_top.env", "WR_CONTROL_VIF", wr_if);
    uvm_config_db#(virtual toggle_synchronizer_fast_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC0_FAST_VIF", sync0_fast_if);
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC0_SLOW_VIF", sync0_slow_if);
    uvm_config_db#(virtual toggle_synchronizer_fast_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC1_FAST_VIF", sync1_fast_if);
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC1_SLOW_VIF", sync1_slow_if);
    uvm_config_db#(virtual toggle_synchronizer_fast_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC2_FAST_VIF", sync2_fast_if);
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
        null, "uvm_test_top.env", "TOGGLE_SYNC2_SLOW_VIF", sync2_slow_if);
    run_test();
  end
endmodule
