interface toggle_synchronizer_fast_if #(
) (input logic fast_clk);
  wire logic f_rst_n;
  wire logic event_in;

  clocking drv_cb @(posedge fast_clk);
    // signals driven by the driver
    output f_rst_n;
    output event_in;
  endclocking

  clocking mon_cb @(posedge fast_clk);
    // signals sampled by the monitor
    input f_rst_n;
    input event_in;
  endclocking
endinterface
