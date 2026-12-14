interface PerLaneID_Generator_if #(
) (input logic MB_CLK);
  wire logic PerLaneID_EN;
  wire logic [1:0] width_degrade_LTSM_Synch;

  wire logic [7:0] Lanes [15:0];
  wire logic [7:0] Valid;
  wire logic VLD_SER_EN;
  wire logic LANE_SER_EN;
  wire logic Done_3;

  clocking drv_cb @(posedge MB_CLK);
    // signals driven by the driver
    output PerLaneID_EN;
    output width_degrade_LTSM_Synch;
  endclocking

  clocking mon_cb @(posedge MB_CLK);
    // Sample DUT inputs and pre-update outputs at the same edge.
    input PerLaneID_EN;
    input width_degrade_LTSM_Synch;
    input Lanes;
    input Valid;
    input VLD_SER_EN;
    input LANE_SER_EN;
    input Done_3;
  endclocking
endinterface
