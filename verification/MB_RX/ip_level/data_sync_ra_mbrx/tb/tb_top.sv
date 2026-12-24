`timescale 1ns/1ps

module tb_top #(
  parameter time FAST_HALF_PERIOD = 2ns,
  parameter time SLOW_HALF_PERIOD = 6ns,
  parameter time SLOW_PHASE       = 1ns
);

import uvm_pkg::*;
  `include "uvm_macros.svh"

  import data_sync_ra_mbrx_pkg::*;

logic fast_clk;
  logic slow_clk;

// ------------------------------------------------------------
  // Clock generation
  // ------------------------------------------------------------

initial begin
    fast_clk = 1'b0;
    forever #(FAST_HALF_PERIOD) fast_clk = ~fast_clk;
  end

initial begin
    slow_clk = 1'b0;
    #(SLOW_PHASE);
    forever #(SLOW_HALF_PERIOD) slow_clk = ~slow_clk;
  end

// ------------------------------------------------------------
  // Interface
  // ------------------------------------------------------------

data_sync_ra_mbrx_if #(
    .WIDTH(WIDTH)
  ) data_sync_ra_mbrx_if_inst (
    .fast_clk(fast_clk),
    .slow_clk(slow_clk)
  );

// ------------------------------------------------------------
  // DUT
  // ------------------------------------------------------------

Data_Sync_RA_MBRX #(
    .WIDTH(WIDTH)
  ) dut (
    .fast_clk   (fast_clk),
    .slow_clk   (slow_clk),
    .fast_reset (data_sync_ra_mbrx_if_inst.fast_reset),
    .slow_reset (data_sync_ra_mbrx_if_inst.slow_reset),
    .Req_Src    (data_sync_ra_mbrx_if_inst.Req_Src),
    .fast_data  (data_sync_ra_mbrx_if_inst.fast_data),
    .Req_Syn    (data_sync_ra_mbrx_if_inst.Req_Syn),
    .slow_data  (data_sync_ra_mbrx_if_inst.slow_data)
  );

// ------------------------------------------------------------
  // UVM configuration
  // ------------------------------------------------------------

initial begin
    uvm_config_db#(virtual data_sync_ra_mbrx_if#(WIDTH))::set(
      null,
      "uvm_test_top",
      "DATA_SYNC_RA_MBRX_VIF",
      data_sync_ra_mbrx_if_inst
    );

run_test();
  end

// ------------------------------------------------------------
  // Bind SVA checker to the DUT
  // ------------------------------------------------------------

bind Data_Sync_RA_MBRX
    data_sync_ra_mbrx_sva #(
      .WIDTH(WIDTH)
    ) sva_inst (.*);

endmodule