interface All_Lanes_LFSR_MBRX_if #(
  parameter LFSR_WIDTH = 23,
  parameter NUM_LANES = 16
) (input logic MB_CLK);
  wire logic RST_n;
  wire logic [4:0] Opcode_Synch;
  wire logic EN;
  wire logic [NUM_LANES-1:0] Data_In;
  wire logic SEL_3;

  wire logic [NUM_LANES-1:0] Data_Out;

  clocking drv_cb @(posedge MB_CLK);
    // signals driven by the driver
    output RST_n;
    output Opcode_Synch;
    output EN;
    output Data_In;
    output SEL_3;
  endclocking

  clocking mon_cb @(posedge MB_CLK);
    // signals sampled by the monitor
    input Data_Out;
  endclocking
endinterface
