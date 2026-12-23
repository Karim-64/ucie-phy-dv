`timescale 1ns/1ps
interface fsm_sbtx_if #(
) (input logic CLK);
  wire logic RST_n;
  wire logic [2:0] OPCODE;
  wire logic Empty_Flag;
  wire logic Patt_Recev;
  wire logic Send_Pattern;
  wire logic Data_Marker_Out;
  wire logic alarm_64;
  wire logic alarm_32;
  wire logic alarm_1ms;
  wire logic patt_alarm;

  wire logic Start_1ms;
  wire logic Ser_En;
  wire logic Patt_Gen_En;
  wire logic FIFO_RD;
  wire logic Patt_Cycle_Done;
  wire logic Out_Reset_Mess;
  wire logic Ser_Done;

  clocking drv_cb @(posedge CLK);
    // Controller & SB_RX signals driven by the driver
    output RST_n;
    output OPCODE;
    output Patt_Recev;
    output Send_Pattern;
    // Live observation inputs for sequence synchronization
    input Empty_Flag;
    input Data_Marker_Out;
    input alarm_64;
    input alarm_32;
    input alarm_1ms;
    input patt_alarm;
    input Start_1ms;
    input Ser_En;
    input Patt_Gen_En;
    input FIFO_RD;
    input Patt_Cycle_Done;
    input Out_Reset_Mess;
    input Ser_Done;
  endclocking

  clocking mon_cb @(posedge CLK);
    // All 11 DUT inputs sampled atomically at #1step before posedge CLK
    input RST_n;
    input OPCODE;
    input Empty_Flag;
    input Patt_Recev;
    input Send_Pattern;
    input Data_Marker_Out;
    input alarm_64;
    input alarm_32;
    input alarm_1ms;
    input patt_alarm;
    // All 7 DUT outputs sampled atomically at #1step before posedge CLK
    input Start_1ms;
    input Ser_En;
    input Patt_Gen_En;
    input FIFO_RD;
    input Patt_Cycle_Done;
    input Out_Reset_Mess;
    input Ser_Done;
  endclocking
endinterface
