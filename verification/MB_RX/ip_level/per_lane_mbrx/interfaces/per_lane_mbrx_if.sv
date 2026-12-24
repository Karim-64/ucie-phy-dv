interface per_lane_mbrx_if #(
  parameter NUM_LANES = 16
) (input logic CLK);
  import per_lane_mbrx_pkg::*;

  wire logic RST_n;
  wire logic Width_Degrade_Update;
  wire logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade;
  LTSM_states LTSM_State;
  wire logic [Pattern_Length-1:0] Lanes_IDs [NUM_LANES-1:0];
  wire logic [NUM_LANES-1:0] LFSR_Pattern;
  wire logic [NUM_LANES-1:0] Compare_ip;
  wire logic [ERROR_THRESHOLD_LENGTH-1:0] Error_Threshold;
  wire logic Comparison_Type;
  wire logic Comparison_EN;

  wire logic Comparison_Done;
  wire logic [NUM_LANES-1:0] Faulty_Lanes;

  clocking drv_cb @(posedge CLK);
    // signals driven by the driver
    output RST_n;
    output Width_Degrade_Update;
    output Width_Degrade;
    output LTSM_State;
    output Lanes_IDs;
    output LFSR_Pattern;
    output Compare_ip;
    output Error_Threshold;
    output Comparison_Type;
    output Comparison_EN;
  endclocking

  clocking mon_cb @(posedge CLK);
    // signals sampled by the monitor
    input Comparison_Done;
    input Faulty_Lanes;
  endclocking
endinterface
