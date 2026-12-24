`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import All_Lanes_LFSR_MBRX_pkg::*;

  bit MB_CLK;

  // Clock generator
  initial begin
    MB_CLK = 0;
    forever begin
      #1 MB_CLK = ~MB_CLK;
    end
  end

  // Interface instantiation
  All_Lanes_LFSR_MBRX_if #(.LFSR_WIDTH(LFSR_WIDTH), .NUM_LANES(NUM_LANES))
      All_Lanes_LFSR_MBRX_if_inst (.MB_CLK(MB_CLK));

  // DUT instantiation
  All_Lanes_LFSR_MBRX #(
    .LFSR_WIDTH(LFSR_WIDTH),
    .NUM_LANES(NUM_LANES)
  ) dut (
    .MB_CLK(MB_CLK),
    .RST_n(All_Lanes_LFSR_MBRX_if_inst.RST_n),
    .Opcode_Synch(Universal_pkg::LTSM_states'(All_Lanes_LFSR_MBRX_if_inst.Opcode_Synch)),
    .EN(All_Lanes_LFSR_MBRX_if_inst.EN),
    .Data_In(All_Lanes_LFSR_MBRX_if_inst.Data_In),
    .SEL_3(All_Lanes_LFSR_MBRX_if_inst.SEL_3),
    .Data_Out(All_Lanes_LFSR_MBRX_if_inst.Data_Out)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual All_Lanes_LFSR_MBRX_if#(LFSR_WIDTH, NUM_LANES))::set(
        null, "uvm_test_top", "ALL_LANES_LFSR_MBRX_VIF", All_Lanes_LFSR_MBRX_if_inst);
    run_test();
  end
endmodule
