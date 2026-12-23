`timescale 1ns/1ps
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import sbtx_top_pkg::*;

  bit LCLK;
  bit SBCLK;

  // Clock generator(s)
  initial begin
    LCLK = 0;
    forever begin
      #2 LCLK = ~LCLK;
    end
  end
  
  initial begin
    SBCLK = 0;
    forever begin
      #5 SBCLK = ~SBCLK;
    end
  end

  // Interface instantiations (one per agent)
  sbtx_top_ctrl_mod_if #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) ctrl_mod_if (.LCLK(LCLK));
  sbtx_top_sbrx_if #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) sbrx_if (.SBCLK(SBCLK));
  sbtx_top_sb_serial_if #(.NC(NC), .FIFO_DEPTH(FIFO_DEPTH), .DATA_WIDTH(DATA_WIDTH)) sb_serial_if (.SBCLK(SBCLK));

  // DUT instantiation
  SB_TX_Top #(
    .NC(NC),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) dut (
    .LCLK(LCLK),
    .SBCLK(SBCLK),
    .RST_n(ctrl_mod_if.RST_n),
    .State(ctrl_mod_if.State),
    .Send_Pattern(ctrl_mod_if.Send_Pattern),
    .Progress_Stop(ctrl_mod_if.Progress_Stop),
    .pl_cfg_crd(ctrl_mod_if.pl_cfg_crd),
    .UIE(ctrl_mod_if.UIE),
    .PHY_Resend_Req(ctrl_mod_if.PHY_Resend_Req),
    .Pattern_Done_Synch(ctrl_mod_if.Pattern_Done_Synch),
    .Ser_Done(ctrl_mod_if.Ser_Done),
    .Comp_Vld(ctrl_mod_if.Comp_Vld),
    .Completion_Message(ctrl_mod_if.Completion_Message),
    .SB_RST_n(sbrx_if.SB_RST_n),
    .Pattern_Detected(sbrx_if.Pattern_Detected),
    .Pattern_Done(sbrx_if.Pattern_Done),
    .SBTX_CLK(sb_serial_if.SBTX_CLK),
    .SBTX_DATA(sb_serial_if.SBTX_DATA)
  );

  // SVA bind (vertical-reuse ready: binds directly to DUT module scope)
  bind SB_TX_Top sbtx_top_sva #(
    .NC(NC),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) u_sbtx_top_sva (
    .LCLK(LCLK),
    .SBCLK(SBCLK),
    .RST_n(RST_n),
    .State(State),
    .Send_Pattern(Send_Pattern),
    .Progress_Stop(Progress_Stop),
    .pl_cfg_crd(pl_cfg_crd),
    .UIE(UIE),
    .PHY_Resend_Req(PHY_Resend_Req),
    .Pattern_Done_Synch(Pattern_Done_Synch),
    .Ser_Done(Ser_Done),
    .Comp_Vld(Comp_Vld),
    .Completion_Message(Completion_Message),
    .SB_RST_n(SB_RST_n),
    .Pattern_Detected(Pattern_Detected),
    .Pattern_Done(Pattern_Done),
    .SBTX_CLK(SBTX_CLK),
    .SBTX_DATA(SBTX_DATA)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual sbtx_top_ctrl_mod_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_CTRL_MOD_VIF", ctrl_mod_if);
    uvm_config_db#(virtual sbtx_top_sbrx_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_SBRX_SBINIT_VIF", sbrx_if);
    uvm_config_db#(virtual sbtx_top_sb_serial_if#(NC, FIFO_DEPTH, DATA_WIDTH))::set(
        null, "uvm_test_top", "SBTX_TOP_SB_SERIAL_VIF", sb_serial_if);
    run_test();
  end
endmodule
