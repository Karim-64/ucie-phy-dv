`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import per_lane_mbrx_pkg::*;

  bit CLK;

  // Clock generator
  initial begin
    CLK = 0;
    forever begin
      #1 CLK = ~CLK;
    end
  end

  // Interface instantiation
  per_lane_mbrx_if #(.NUM_LANES(NUM_LANES))
      per_lane_mbrx_if_inst (.CLK(CLK));

  // DUT instantiation
  Per_Lane_MBRX #(
    .NUM_LANES(NUM_LANES)
  ) dut (
    .CLK(CLK),
    .RST_n(per_lane_mbrx_if_inst.RST_n),
    .Width_Degrade_Update(per_lane_mbrx_if_inst.Width_Degrade_Update),
    .Width_Degrade(per_lane_mbrx_if_inst.Width_Degrade),
    .LTSM_State(Universal_pkg::LTSM_states'(per_lane_mbrx_if_inst.LTSM_State)),
    .Lanes_IDs(per_lane_mbrx_if_inst.Lanes_IDs),
    .LFSR_Pattern(per_lane_mbrx_if_inst.LFSR_Pattern),
    .Compare_ip(per_lane_mbrx_if_inst.Compare_ip),
    .Error_Threshold(per_lane_mbrx_if_inst.Error_Threshold),
    .Comparison_Type(per_lane_mbrx_if_inst.Comparison_Type),
    .Comparison_EN(per_lane_mbrx_if_inst.Comparison_EN),
    .Comparison_Done(per_lane_mbrx_if_inst.Comparison_Done),
    .Faulty_Lanes(per_lane_mbrx_if_inst.Faulty_Lanes)
  );

  // Bind SVA module to DUT
  bind Per_Lane_MBRX per_lane_mbrx_sva sva_inst (tb_top.per_lane_mbrx_if_inst);

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual per_lane_mbrx_if#(NUM_LANES))::set(
        null, "uvm_test_top", "PER_LANE_MBRX_VIF", per_lane_mbrx_if_inst);
    run_test();
  end
endmodule
