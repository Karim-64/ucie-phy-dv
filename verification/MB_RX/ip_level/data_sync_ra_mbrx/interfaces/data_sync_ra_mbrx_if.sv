interface data_sync_ra_mbrx_if #(
  parameter WIDTH = 2
) (input logic fast_clk,slow_clk);
  wire logic fast_reset;
  wire logic slow_reset;
  wire logic Req_Src;
  wire logic [WIDTH-1:0] fast_data;

  wire logic Req_Syn;
  wire logic [WIDTH-1:0] slow_data;

  clocking fast_drv_cb @(posedge fast_clk);
    // signals driven by the driver
    output fast_reset;
    output Req_Src;
    output fast_data;
  endclocking

  clocking slow_drv_cb @(posedge slow_clk);
    // signals driven by the driver
    output slow_reset;
  endclocking

  clocking slow_mon_cb @(posedge slow_clk);
    // signals sampled by the monitor
    input Req_Syn;
    input slow_data;
  endclocking

  clocking fast_mon_cb @(posedge fast_clk);
  endclocking
  
endinterface
