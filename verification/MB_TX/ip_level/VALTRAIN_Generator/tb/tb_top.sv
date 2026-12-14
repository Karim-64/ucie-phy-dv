`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import VALTRAIN_Generator_pkg::*;

  bit MB_CLK;

  // Clock generator
  initial begin
    MB_CLK = 0;
    forever begin
      #1 MB_CLK = ~MB_CLK;
    end
  end

  // Interface instantiation
  VALTRAIN_Generator_if #()
      VALTRAIN_Generator_if_inst (.MB_CLK(MB_CLK));

  // DUT instantiation
  VALTRAIN_Generator #(
  ) dut (
    .MB_CLK(MB_CLK),
    .VALTRAIN_EN(VALTRAIN_Generator_if_inst.VALTRAIN_EN),
    .Valid(VALTRAIN_Generator_if_inst.Valid),
    .VLD_SER_EN(VALTRAIN_Generator_if_inst.VLD_SER_EN),
    .Done_1(VALTRAIN_Generator_if_inst.Done_1)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual VALTRAIN_Generator_if#())::set(
        null, "uvm_test_top", "VALTRAIN_GENERATOR_VIF", VALTRAIN_Generator_if_inst);
    run_test("VALTRAIN_Generator_base_test");
  end
endmodule
