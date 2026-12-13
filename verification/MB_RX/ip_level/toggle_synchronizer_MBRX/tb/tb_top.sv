`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import toggle_synchronizer_pkg::*;

  bit slow_clk, fast_clk;

  // Clock generator
  initial begin
    slow_clk = 0;
    forever begin
      #7 slow_clk = ~slow_clk;
    end
  end

  initial begin
    fast_clk = 0;
    forever begin
      #5 fast_clk = ~fast_clk;
    end
  end

  // Interface instantiation
  toggle_synchronizer_slow_if #()
      toggle_synchronizer_slow_if_inst (.slow_clk(slow_clk));

  toggle_synchronizer_fast_if #()
      toggle_synchronizer_fast_if_inst (.fast_clk(fast_clk));

  // DUT instantiation
  toggle_synchronizer_MBRX #(
  ) dut (
    .slow_clk(slow_clk),
    .fast_clk(fast_clk),
    .s_rst_n(toggle_synchronizer_slow_if_inst.s_rst_n),
    .f_rst_n(toggle_synchronizer_fast_if_inst.f_rst_n),
    .event_in(toggle_synchronizer_fast_if_inst.event_in),
    .event_out(toggle_synchronizer_slow_if_inst.event_out)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual toggle_synchronizer_slow_if#())::set(
        null, "uvm_test_top", "TOGGLE_SYNCHRONIZER_SLOW_VIF", toggle_synchronizer_slow_if_inst);
    uvm_config_db#(virtual toggle_synchronizer_fast_if#())::set(
        null, "uvm_test_top", "TOGGLE_SYNCHRONIZER_FAST_VIF", toggle_synchronizer_fast_if_inst);
    run_test();
  end
endmodule
