interface TX_Controller_if #(
) (input logic MB_CLK);
  wire logic [4:0] Opcode_Synch;
  wire logic RST_n;
  wire logic Start_LTSM_Synch;
  wire logic Done_1;
  wire logic Done_2;
  wire logic Done_3;
  wire logic EMPTY;
  wire logic EMPTY_2;
  wire logic [1:0] width_degrade_LTSM_Synch;

  wire logic VALTRAIN_EN;
  wire logic BYTE_MAP_EN;
  wire logic PerLaneID_EN;
  wire logic PN_EN;
  wire logic Scramble_EN;
  wire logic [1:0] SEL_1;
  wire logic SEL_2;
  wire logic SEL_5;
  wire logic End_LTSM;
  wire logic RD_EN;
  wire logic RD_EN_2;

  clocking drv_cb @(posedge MB_CLK);
    // signals driven by the driver
    output Opcode_Synch;
    output RST_n;
    output Start_LTSM_Synch;
    output EMPTY;
    output EMPTY_2;
    output width_degrade_LTSM_Synch;
  endclocking

  clocking mon_cb @(posedge MB_CLK);
    // signals sampled by the monitor
    input VALTRAIN_EN;
    input BYTE_MAP_EN;
    input PerLaneID_EN;
    input PN_EN;
    input Scramble_EN;
    input SEL_1;
    input SEL_2;
    input SEL_5;
    input End_LTSM;
    input RD_EN;
    input RD_EN_2;
  endclocking
endinterface
