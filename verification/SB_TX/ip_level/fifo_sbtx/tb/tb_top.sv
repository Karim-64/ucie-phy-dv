`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import FIFO_SBTX_pkg::*;

  bit clk;

  // Clock generator
  initial begin
    clk = 0;
    forever begin
      #1 clk = ~clk;
    end
  end

  // Interface instantiation
  FIFO_SBTX_if #(.FIFO_WIDTH(FIFO_WIDTH), .FIFO_DEPTH(FIFO_DEPTH))
      FIFO_SBTX_if_inst (.clk(clk));

  // DUT instantiation
  FIFO_SBTX #(
    .FIFO_WIDTH(FIFO_WIDTH)
    // ,.FIFO_DEPTH(FIFO_DEPTH)
  ) dut (
    .clk(clk),
    .rst_n(FIFO_SBTX_if_inst.rst_n),
    .wr_en(FIFO_SBTX_if_inst.wr_en),
    .rd_en(FIFO_SBTX_if_inst.rd_en),
    .data_in(FIFO_SBTX_if_inst.data_in),
    .Data_Marker(FIFO_SBTX_if_inst.data_marker),
    .Reg_Acc_Marker(FIFO_SBTX_if_inst.reg_acc_marker),
    .Reg_Acc_Data_Marker(FIFO_SBTX_if_inst.reg_acc_data_marker),
    .Comp_Marker(FIFO_SBTX_if_inst.comp_marker),
    .Req_Resp_Marker(FIFO_SBTX_if_inst.req_resp_marker),
    .data_out(FIFO_SBTX_if_inst.data_out),
    .Data_Marker_Out(FIFO_SBTX_if_inst.data_marker_out),
    .Reg_Acc_Marker_Out(FIFO_SBTX_if_inst.reg_acc_marker_out),
    .Reg_Acc_Data_Marker_Out(FIFO_SBTX_if_inst.reg_acc_data_marker_out),
    .Comp_Marker_Out(FIFO_SBTX_if_inst.comp_marker_out),
    .empty(FIFO_SBTX_if_inst.empty),
    .rd_ack(FIFO_SBTX_if_inst.rd_ack)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual FIFO_SBTX_if#(FIFO_WIDTH, FIFO_DEPTH))::set(
        null, "uvm_test_top", "FIFO_SBTX_VIF", FIFO_SBTX_if_inst);
    run_test();
  end

  // SVA checker
  bind FIFO_SBTX FIFO_SBTX_sva u_fifo_sbtx_sva (.vif(tb_top.FIFO_SBTX_if_inst));
endmodule
