`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import TX_Controller_pkg::*;

  bit MB_CLK;

  // Clock generator
  initial begin
    MB_CLK = 0;
    forever begin
      #1 MB_CLK = ~MB_CLK;
    end
  end

  // Interface instantiation
  TX_Controller_if #()
      TX_Controller_if_inst (.MB_CLK(MB_CLK));

  VALTRAIN_Generator_bfm_if valtrain_bfm_if (.clk(MB_CLK));
  Byte_Mapper_bfm_if byte_mapper_bfm_if (.clk(MB_CLK));
  PerLaneID_Generator_bfm_if perlaneid_bfm_if (.clk(MB_CLK));

  assign valtrain_bfm_if.VALTRAIN_EN = TX_Controller_if_inst.VALTRAIN_EN;
  assign TX_Controller_if_inst.Done_1 = valtrain_bfm_if.Done_1;
  assign byte_mapper_bfm_if.byte_map_en = TX_Controller_if_inst.BYTE_MAP_EN;
  assign byte_mapper_bfm_if.width_degrade_LTSM_Synch = TX_Controller_if_inst.width_degrade_LTSM_Synch;
  assign TX_Controller_if_inst.Done_2 = byte_mapper_bfm_if.done_2;
  assign perlaneid_bfm_if.perlaneid_en = TX_Controller_if_inst.PerLaneID_EN;
  assign TX_Controller_if_inst.Done_3 = perlaneid_bfm_if.done_3;

  VALTRAIN_Generator_bfm valtrain_bfm (
    .clk(MB_CLK),
    .VALTRAIN_EN(valtrain_bfm_if.VALTRAIN_EN),
    .Done_1(valtrain_bfm_if.Done_1)
  );

  Byte_Mapper_bfm byte_mapper_bfm (
    .clk(MB_CLK),
    .byte_map_en(byte_mapper_bfm_if.byte_map_en),
    .width_degrade_LTSM_Synch(byte_mapper_bfm_if.width_degrade_LTSM_Synch),
    .done_2(byte_mapper_bfm_if.done_2)
  );

  PerLaneID_Generator_bfm perlaneid_bfm (
    .clk(MB_CLK),
    .perlaneid_en(perlaneid_bfm_if.perlaneid_en),
    .done_3(perlaneid_bfm_if.done_3)
  );

  // DUT instantiation
  TX_Controller #(
  ) dut (
    .MB_CLK(MB_CLK),
    .Opcode_Synch(TX_Controller_if_inst.Opcode_Synch),
    .RST_n(TX_Controller_if_inst.RST_n),
    .Start_LTSM_Synch(TX_Controller_if_inst.Start_LTSM_Synch),
    .Done_1(TX_Controller_if_inst.Done_1),
    .Done_2(TX_Controller_if_inst.Done_2),
    .Done_3(TX_Controller_if_inst.Done_3),
    .EMPTY(TX_Controller_if_inst.EMPTY),
    .EMPTY_2(TX_Controller_if_inst.EMPTY_2),
    .width_degrade_LTSM_Synch(TX_Controller_if_inst.width_degrade_LTSM_Synch),
    .VALTRAIN_EN(TX_Controller_if_inst.VALTRAIN_EN),
    .BYTE_MAP_EN(TX_Controller_if_inst.BYTE_MAP_EN),
    .PerLaneID_EN(TX_Controller_if_inst.PerLaneID_EN),
    .PN_EN(TX_Controller_if_inst.PN_EN),
    .Scramble_EN(TX_Controller_if_inst.Scramble_EN),
    .SEL_1(TX_Controller_if_inst.SEL_1),
    .SEL_2(TX_Controller_if_inst.SEL_2),
    .SEL_5(TX_Controller_if_inst.SEL_5),
    .End_LTSM(TX_Controller_if_inst.End_LTSM),
    .RD_EN(TX_Controller_if_inst.RD_EN),
    .RD_EN_2(TX_Controller_if_inst.RD_EN_2)
  );

  bind TX_Controller TX_Controller_assertions u_tx_controller_assertions (.*);

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual TX_Controller_if#())::set(
        null, "uvm_test_top", "TX_CONTROLLER_VIF", TX_Controller_if_inst);
    uvm_config_db#(virtual VALTRAIN_Generator_bfm_if)::set(
        null, "uvm_test_top", "VALTRAIN_GENERATOR_BFM_VIF", valtrain_bfm_if);
    uvm_config_db#(virtual Byte_Mapper_bfm_if)::set(
        null, "uvm_test_top", "BYTE_MAPPER_BFM_VIF", byte_mapper_bfm_if);
    uvm_config_db#(virtual PerLaneID_Generator_bfm_if)::set(
        null, "uvm_test_top", "PERLANEID_GENERATOR_BFM_VIF", perlaneid_bfm_if);
    run_test();
  end
endmodule
