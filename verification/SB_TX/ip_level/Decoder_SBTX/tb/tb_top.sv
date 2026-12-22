`timescale 1ns/1ps
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import Decoder_SBTX_pkg::*;

  bit clk;

  // Clock generator(s)
  initial begin
    clk = 0;
    forever begin
      #1 clk = ~clk;
    end
  end

  // Interface instantiations (one per agent)
  Decoder_SBTX_control_if #(.NC(NC)) control_if (.clk(clk));
  Decoder_SBTX_fifo_if #(.NC(NC)) fifo_if (.clk(clk));
  Decoder_SBTX_uirb_if #(.NC(NC)) uirb_if (.clk(clk));
  Decoder_SBTX_pe_if #(.NC(NC)) pe_if (.clk(clk));
  Decoder_SBTX_demux_if #(.NC(NC)) demux_if (.clk(clk));

  // DUT instantiation
  Decoder_SBTX #(
    .NC(NC)
  ) dut (
    .CLK(clk),
    .RST_n(control_if.rst_n),
    .state(control_if.state),
    .Progress_Stop(control_if.progress_stop),
    .Credit(demux_if.credit),
    .Sel(demux_if.sel),
    .Output_Message(demux_if.output_message),
    .RD_EN(fifo_if.rd_en),
    .Empty_Flag(fifo_if.empty_flag),
    .Interface_Message(fifo_if.interface_message),
    .Data_Marker_Out(fifo_if.data_marker_out),
    .Reg_Acc_Marker_Out(fifo_if.reg_acc_marker_out),
    .Reg_Acc_Data_Marker_Out(fifo_if.reg_acc_data_marker_out),
    .Comp_Marker_Out(fifo_if.comp_marker_out),
    .rd_ack(fifo_if.rd_ack),
    .Data_Marker(pe_if.data_marker),
    .Comp_Marker(pe_if.comp_marker),
    .D2D_En(pe_if.d2d_en),
    .D2D_Resend_Req(pe_if.d2d_resend_req),
    .UIRB_BE(uirb_if.uirb_be),
    .UIRB_WR_EN(uirb_if.uirb_wr_en),
    .UIRB_RD_EN(uirb_if.uirb_rd_en),
    .UIRB_Addr(uirb_if.uirb_addr),
    .UIRB_Done(uirb_if.uirb_done),
    .UIRB_Resp(uirb_if.uirb_resp)
  );

  // SVA bind (vertical-reuse ready: binds directly to DUT module scope)
  bind Decoder_SBTX Decoder_SBTX_sva #(
    .NC(NC)
  ) u_Decoder_SBTX_sva (
    .CLK(CLK),
    .RST_n(RST_n),
    .state(state),
    .Progress_Stop(Progress_Stop),
    .Credit(Credit),
    .Sel(Sel),
    .Output_Message(Output_Message),
    .RD_EN(RD_EN),
    .Empty_Flag(Empty_Flag),
    .Interface_Message(Interface_Message),
    .Data_Marker_Out(Data_Marker_Out),
    .Reg_Acc_Marker_Out(Reg_Acc_Marker_Out),
    .Reg_Acc_Data_Marker_Out(Reg_Acc_Data_Marker_Out),
    .Comp_Marker_Out(Comp_Marker_Out),
    .rd_ack(rd_ack),
    .Data_Marker(Data_Marker),
    .Comp_Marker(Comp_Marker),
    .D2D_En(D2D_En),
    .D2D_Resend_Req(D2D_Resend_Req),
    .UIRB_BE(UIRB_BE),
    .UIRB_WR_EN(UIRB_WR_EN),
    .UIRB_RD_EN(UIRB_RD_EN),
    .UIRB_Addr(UIRB_Addr),
    .UIRB_Done(UIRB_Done),
    .UIRB_Resp(UIRB_Resp)
  );

  // Connect demux dout0 (sel == 2'b00 -> UIRB_Data) to demux_if and uirb_if
  assign demux_if.dout0  = (demux_if.sel === 2'b00) ? demux_if.output_message : '0;
  assign uirb_if.uirb_data = demux_if.dout0;

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual Decoder_SBTX_control_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_CONTROL_VIF", control_if);
    uvm_config_db#(virtual Decoder_SBTX_fifo_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_FIFO_VIF", fifo_if);
    uvm_config_db#(virtual Decoder_SBTX_uirb_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_UIRB_VIF", uirb_if);
    uvm_config_db#(virtual Decoder_SBTX_pe_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_PE_VIF", pe_if);
    uvm_config_db#(virtual Decoder_SBTX_demux_if#(NC))::set(
        null, "uvm_test_top", "DECODER_SBTX_DEMUX_VIF", demux_if);
    run_test();
  end
endmodule
