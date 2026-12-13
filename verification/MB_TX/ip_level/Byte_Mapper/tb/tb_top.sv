`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import Byte_Mapper_pkg::*;

  bit clk;

  // Clock generator
  initial begin
    clk = 0;
    forever begin
      #1 clk = ~clk;
    end
  end

  // Interface instantiation
  Byte_Mapper_if #()
      Byte_Mapper_if_inst (.clk(clk));

  // DUT instantiation
  Byte_Mapper #(
  ) dut (
    .MB_CLK(clk),
    .BYTE_MAP_EN(Byte_Mapper_if_inst.BYTE_MAP_EN),
    .width_degrade_LTSM_Synch(Byte_Mapper_if_inst.width_degrade_LTSM_Synch),
    .lp_data_Synch(Byte_Mapper_if_inst.lp_data_Synch),
    .Lanes(Byte_Mapper_if_inst.Lanes),
    .Valid(Byte_Mapper_if_inst.Valid),
    .VLD_SER_EN(Byte_Mapper_if_inst.VLD_SER_EN),
    .LANE_SER_EN(Byte_Mapper_if_inst.LANE_SER_EN),
    .Done_2(Byte_Mapper_if_inst.Done_2)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual Byte_Mapper_if#())::set(
        null, "uvm_test_top", "BYTE_MAPPER_VIF", Byte_Mapper_if_inst);
    run_test();
  end

  initial begin
    // Scale to -9 (ns), 0 decimal places, suffix " ns"
    $timeformat(-9, 0, " ns", 0);
  end
endmodule
