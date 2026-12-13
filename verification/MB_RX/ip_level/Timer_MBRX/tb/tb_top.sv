`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import Timer_MBRX_pkg::*;

  bit clk;

  // Clock generator
  initial begin
    clk = 0;
    forever begin
      #1 clk = ~clk;
    end
  end

  // Interface instantiation
  Timer_MBRX_if #(.NO_OF_CYCLES(NO_OF_CYCLES))
      Timer_MBRX_if_inst (.clk(clk));

  // DUT instantiation
  Timer_MBRX #(
    .NO_OF_CYCLES(NO_OF_CYCLES)
  ) dut (
    .clk(clk),
    .rst_n(Timer_MBRX_if_inst.rst_n),
    .start(Timer_MBRX_if_inst.start),
    .alarm(Timer_MBRX_if_inst.alarm)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual Timer_MBRX_if#(NO_OF_CYCLES))::set(
        null, "uvm_test_top", "TIMER_MBRX_VIF", Timer_MBRX_if_inst);
    run_test("Timer_MBRX_base_test");
  end
endmodule
