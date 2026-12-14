module PerLaneID_Generator_assertions (
  input logic MB_CLK,
  input logic PerLaneID_EN,
  input logic [1:0] width_degrade_LTSM_Synch,
  input logic [7:0] Lanes [15:0],
  input logic [7:0] Valid,
  input logic VLD_SER_EN,
  input logic LANE_SER_EN,
  input logic Done_3
);
  // Add design-specific assertions here.
endmodule

bind PerLaneID_Generator PerLaneID_Generator_assertions
  PerLaneID_Generator_assertions_inst (
    .MB_CLK(MB_CLK),
    .PerLaneID_EN(PerLaneID_EN),
    .width_degrade_LTSM_Synch(width_degrade_LTSM_Synch),
    .Lanes(Lanes),
    .Valid(Valid),
    .VLD_SER_EN(VLD_SER_EN),
    .LANE_SER_EN(LANE_SER_EN),
    .Done_3(Done_3)
  );
