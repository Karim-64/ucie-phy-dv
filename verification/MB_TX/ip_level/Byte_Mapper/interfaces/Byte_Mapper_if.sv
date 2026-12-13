interface Byte_Mapper_if #(
) (input logic clk);
  wire logic BYTE_MAP_EN;
  wire logic [1:0] width_degrade_LTSM_Synch;
  wire logic [63:0][7:0] lp_data_Synch;

  wire logic [7:0] Lanes [15:0];
  wire logic [7:0] Valid;
  wire logic VLD_SER_EN;
  wire logic LANE_SER_EN;
  wire logic Done_2;

  clocking drv_cb @(posedge clk);
    // signals driven by the driver
    output BYTE_MAP_EN;
    output width_degrade_LTSM_Synch;
    output lp_data_Synch;
  endclocking

  clocking mon_cb @(posedge clk);
    // signals sampled by the monitor
    input Lanes;
    input Valid;
    input VLD_SER_EN;
    input LANE_SER_EN;
    input Done_2;
  endclocking
endinterface
