`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import PerLaneID_Generator_pkg::*;

  bit MB_CLK;

  // Clock generator
  initial begin
    MB_CLK = 0;
    forever begin
      #1 MB_CLK = ~MB_CLK;
    end
  end

  // Interface instantiation
  PerLaneID_Generator_if #()
      PerLaneID_Generator_if_inst (.MB_CLK(MB_CLK));

  // DUT instantiation
  PerLaneID_Generator #(
  ) dut (
    .MB_CLK(MB_CLK),
    .PerLaneID_EN(PerLaneID_Generator_if_inst.PerLaneID_EN),
    .width_degrade_LTSM_Synch(PerLaneID_Generator_if_inst.width_degrade_LTSM_Synch),
    .Lanes(PerLaneID_Generator_if_inst.Lanes),
    .Valid(PerLaneID_Generator_if_inst.Valid),
    .VLD_SER_EN(PerLaneID_Generator_if_inst.VLD_SER_EN),
    .LANE_SER_EN(PerLaneID_Generator_if_inst.LANE_SER_EN),
    .Done_3(PerLaneID_Generator_if_inst.Done_3)
  );

  bind PerLaneID_Generator PerLaneID_Generator_assertions u_perlaneid_assertions (
    .MB_CLK(MB_CLK),
    .PerLaneID_EN(PerLaneID_EN),
    .width_degrade_LTSM_Synch(width_degrade_LTSM_Synch),
    .registered_width(width_degrade_LTSM_Synch_reg),
    .Lanes(Lanes),
    .Valid(Valid),
    .VLD_SER_EN(VLD_SER_EN),
    .LANE_SER_EN(LANE_SER_EN),
    .Done_3(Done_3)
  );
  
  // Config DB & test start
  initial begin
    uvm_config_db#(virtual PerLaneID_Generator_if#())::set(
        null, "uvm_test_top", "PERLANEID_GENERATOR_VIF", PerLaneID_Generator_if_inst);
    run_test();
  end
endmodule
