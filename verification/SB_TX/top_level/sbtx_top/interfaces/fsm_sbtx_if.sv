`timescale 1ns/1ps
interface fsm_sbtx_if (
  input wire logic       CLK,
  inout wire logic       RST_n,
  inout wire logic [2:0] OPCODE,
  input wire logic       Empty_Flag,
  inout wire logic       Patt_Recev,
  inout wire logic       Send_Pattern,
  input wire logic       Data_Marker_Out,
  input wire logic       alarm_64,
  input wire logic       alarm_32,
  input wire logic       alarm_1ms,
  input wire logic       patt_alarm,

  input wire logic       Start_1ms,
  input wire logic       Ser_En,
  input wire logic       Patt_Gen_En,
  input wire logic       FIFO_RD,
  input wire logic       Patt_Cycle_Done,
  input wire logic       Out_Reset_Mess,
  input wire logic       Ser_Done
);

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
