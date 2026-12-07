`timescale 1ns/1ps
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import fsm_sbtx_pkg::*;

  bit CLK;

  // Clock generator (800 MHz nominal, 1.25 ns period)
  initial begin
    CLK = 0;
    forever begin
      #625ps CLK = ~CLK;
    end
  end

  // Interface instantiation
  fsm_sbtx_if #() fsm_sbtx_if_inst (.CLK(CLK));
  fifo_bfm_if     fifo_bfm_if_inst (.CLK(CLK));

  // DUT instantiation
  TX_FSM_SBTX dut (
    .CLK             (CLK),
    .RST_n           (fsm_sbtx_if_inst.RST_n),
    .OPCODE          (fsm_sbtx_if_inst.OPCODE),
    .Empty_Flag      (fsm_sbtx_if_inst.Empty_Flag),
    .Patt_Recev      (fsm_sbtx_if_inst.Patt_Recev),
    .Send_Pattern    (fsm_sbtx_if_inst.Send_Pattern),
    .Data_Marker_Out (fsm_sbtx_if_inst.Data_Marker_Out),
    .alarm_64        (fsm_sbtx_if_inst.alarm_64),
    .alarm_32        (fsm_sbtx_if_inst.alarm_32),
    .alarm_1ms       (fsm_sbtx_if_inst.alarm_1ms),
    .patt_alarm      (fsm_sbtx_if_inst.patt_alarm),
    .Start_1ms       (fsm_sbtx_if_inst.Start_1ms),
    .Ser_En          (fsm_sbtx_if_inst.Ser_En),
    .Patt_Gen_En     (fsm_sbtx_if_inst.Patt_Gen_En),
    .FIFO_RD         (fsm_sbtx_if_inst.FIFO_RD),
    .Patt_Cycle_Done (fsm_sbtx_if_inst.Patt_Cycle_Done),
    .Out_Reset_Mess  (fsm_sbtx_if_inst.Out_Reset_Mess),
    .Ser_Done        (fsm_sbtx_if_inst.Ser_Done)
  );

  //////////////////////////////////////////////////////////
  // BFMs instantiation (matching SB_TX_Top connections)
  //////////////////////////////////////////////////////////

  // In SB_TX_Top, Pattern_Generator_SBTX and Serializer_64_SBTX register
  // start_p_g / start_s from Patt_Gen_En / Ser_En and feed (start_s | start_p_g)
  // into Timer_64 so exactly 64 active UI elapse before alarm_64 asserts.
  logic start_64;
  always_ff @(posedge CLK or negedge fsm_sbtx_if_inst.RST_n) begin
    if (!fsm_sbtx_if_inst.RST_n)
      start_64 <= 1'b0;
    else
      start_64 <= (fsm_sbtx_if_inst.Patt_Gen_En | fsm_sbtx_if_inst.Ser_En);
  end

  // timer_64 instantiation
  Timer_SBTX #(
    .NO_OF_CYCLES(64)
  ) timer_64_inst (
    .clk   (CLK),
    .rst_n (fsm_sbtx_if_inst.RST_n),
    .start (start_64),
    .alarm (fsm_sbtx_if_inst.alarm_64)
  );

  // timer_32 instantiation (started by alarm_64, matching SB_TX_Top)
  Timer_SBTX #(
    .NO_OF_CYCLES(32)
  ) timer_32_inst (
    .clk   (CLK),
    .rst_n (fsm_sbtx_if_inst.RST_n),
    .start (fsm_sbtx_if_inst.alarm_64),
    .alarm (fsm_sbtx_if_inst.alarm_32)
  );

  // timer_1ms instantiation
  Timer_ms_SBTX #(
    .CLK_FREQ_HZ(800_000_000),
    .FACTOR(1_000_000) // 1ms scaled to 800 cycles -> 8ms timeout = 6400 cycles
  ) timer_1ms_inst (
    .clk        (CLK),
    .rst_n      (fsm_sbtx_if_inst.RST_n),
    .start      (fsm_sbtx_if_inst.Start_1ms),
    .alarm      (fsm_sbtx_if_inst.alarm_1ms),
    .patt_alarm (fsm_sbtx_if_inst.patt_alarm)
  );

  // FIFO BFM instantiation
  fifo_bfm u_fifo_bfm (
    .clk             (CLK),
    .rst_n           (fsm_sbtx_if_inst.RST_n),
    .data_marker_in  (fifo_bfm_if_inst.data_marker_in),
    .fifo_wr         (fifo_bfm_if_inst.fifo_wr),
    .fifo_rd         (fsm_sbtx_if_inst.FIFO_RD),
    .empty_flag      (fsm_sbtx_if_inst.Empty_Flag),
    .data_marker_out (fsm_sbtx_if_inst.Data_Marker_Out)
  );
  //////////////////////////////////////////////////////////

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual fsm_sbtx_if#())::set(
        null, "uvm_test_top", "FSM_SBTX_VIF", fsm_sbtx_if_inst);
    uvm_config_db#(virtual fifo_bfm_if)::set(
        null, "uvm_test_top", "FIFO_BFM_VIF", fifo_bfm_if_inst);
    run_test();
  end
endmodule
