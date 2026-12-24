interface toggle_synchronizer_slow_if #(
) (input logic slow_clk);
  wire logic s_rst_n;

  wire logic event_out;

  clocking drv_cb @(posedge slow_clk);
    // signals driven by the driver
    output s_rst_n;
  endclocking

  clocking mon_cb @(posedge slow_clk);
    // signals sampled by the monitor
    input event_out;
    input s_rst_n;
  endclocking
endinterface
