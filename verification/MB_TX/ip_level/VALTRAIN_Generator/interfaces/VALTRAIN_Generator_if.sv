interface VALTRAIN_Generator_if #(
) (input logic MB_CLK);
  wire logic VALTRAIN_EN;

  wire logic [7:0] Valid;
  wire logic VLD_SER_EN;
  wire logic Done_1;

  clocking drv_cb @(posedge MB_CLK);
    // signals driven by the driver
    output VALTRAIN_EN;
  endclocking

  clocking mon_cb @(posedge MB_CLK);
    // signals sampled by the monitor
    input Valid;
    input VLD_SER_EN;
    input Done_1;
  endclocking
endinterface
