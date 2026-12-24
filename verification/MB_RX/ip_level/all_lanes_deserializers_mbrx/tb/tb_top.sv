`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import all_lanes_deserializers_mbrx_pkg::*;

  bit CLK;

  // Clock generator
  initial begin
    CLK = 0;
    forever begin
      #1 CLK = ~CLK;
    end
  end

  // Interface instantiation
  all_lanes_deserializers_mbrx_if #(.FRAME_LENGTH(FRAME_LENGTH), .NUM_LANES(NUM_LANES), .W_D_SIZE(W_D_SIZE))
      all_lanes_deserializers_mbrx_if_inst (.CLK(CLK));

  // DUT instantiation
  All_Lanes_Deserializers_MBRX #(
    .FRAME_LENGTH(FRAME_LENGTH),
    .NUM_LANES(NUM_LANES)
  ) dut (
    .CLK(CLK),
    .RST_n(all_lanes_deserializers_mbrx_if_inst.RST_n),
    .Deserializer_EN1(all_lanes_deserializers_mbrx_if_inst.Deserializer_EN1),
    .Deserializer_EN2(all_lanes_deserializers_mbrx_if_inst.Deserializer_EN2),
    .Data_Lanes(all_lanes_deserializers_mbrx_if_inst.Data_Lanes),
    .All_Lanes(all_lanes_deserializers_mbrx_if_inst.All_Lanes)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual all_lanes_deserializers_mbrx_if#(FRAME_LENGTH, NUM_LANES, W_D_SIZE))::set(
        null, "uvm_test_top", "ALL_LANES_DESERIALIZERS_MBRX_VIF", all_lanes_deserializers_mbrx_if_inst);
    run_test();
  end
endmodule
