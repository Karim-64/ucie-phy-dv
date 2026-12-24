interface all_lanes_deserializers_mbrx_if #(
  parameter FRAME_LENGTH = 8,
  parameter NUM_LANES = 16,
  parameter W_D_SIZE = FRAME_LENGTH * NUM_LANES
) (input logic CLK);
  wire logic RST_n;
  wire logic Deserializer_EN1;
  wire logic Deserializer_EN2;
  wire logic [NUM_LANES-1:0] Data_Lanes;

  wire logic [W_D_SIZE-1:0] All_Lanes;

  clocking drv_cb @(posedge CLK);
    // signals driven by the driver
    output RST_n;
    output Deserializer_EN1;
    output Deserializer_EN2;
    output Data_Lanes;
  endclocking

  clocking mon_cb @(posedge CLK);
    // signals sampled by the monitor
    input All_Lanes;
  endclocking
endinterface
