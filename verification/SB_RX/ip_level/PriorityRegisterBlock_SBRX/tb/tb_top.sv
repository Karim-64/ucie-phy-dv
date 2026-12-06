`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import PriorityRegisterBlock_SBRX_pkg::*;

  bit lclk;

  // Clock generator
  initial begin
    lclk = 0;
    forever begin
      #1 lclk = ~lclk;
    end
  end

  // Interface instantiation
  PriorityRegisterBlock_SBRX_if #(.DATA_WIDTH(DATA_WIDTH), .CHUNK_WIDTH(CHUNK_WIDTH))
      PriorityRegisterBlock_SBRX_if_inst (.lclk(lclk));

  // DUT instantiation
  PriorityRegisterBlock_SBRX #(
    .DATA_WIDTH(DATA_WIDTH),
    .CHUNK_WIDTH(CHUNK_WIDTH)
  ) dut (
    .lclk(lclk),
    .sys_rst(PriorityRegisterBlock_SBRX_if_inst.sys_rst),
    .completion_pkt_data(PriorityRegisterBlock_SBRX_if_inst.completion_pkt_data),
    .sync_fifo_data(PriorityRegisterBlock_SBRX_if_inst.sync_fifo_data),
    .request_pkt_data(PriorityRegisterBlock_SBRX_if_inst.request_pkt_data),
    .completion_pkt_empty(PriorityRegisterBlock_SBRX_if_inst.completion_pkt_empty),
    .sync_fifo_empty(PriorityRegisterBlock_SBRX_if_inst.sync_fifo_empty),
    .request_pkt_empty(PriorityRegisterBlock_SBRX_if_inst.request_pkt_empty),
    .active_flag(PriorityRegisterBlock_SBRX_if_inst.active_flag),
    .avail_credit(PriorityRegisterBlock_SBRX_if_inst.avail_credit),
    .lp_clk_ack(PriorityRegisterBlock_SBRX_if_inst.lp_clk_ack),
    .reg_out(PriorityRegisterBlock_SBRX_if_inst.pl_cfg),
    .data_valid(PriorityRegisterBlock_SBRX_if_inst.pl_cfg_vld),
    .completion_rd_en(PriorityRegisterBlock_SBRX_if_inst.completion_rd_en),
    .sync_rd_en(PriorityRegisterBlock_SBRX_if_inst.sync_rd_en),
    .request_rd_en(PriorityRegisterBlock_SBRX_if_inst.request_rd_en),
    .credit_decr(PriorityRegisterBlock_SBRX_if_inst.credit_decr),
    .clk_hs_start(PriorityRegisterBlock_SBRX_if_inst.clk_hs_start)
  );

  // Bind black-box specification SVA module to the DUT module boundary
  bind PriorityRegisterBlock_SBRX PriorityRegisterBlock_SBRX_sva #(
    .DATA_WIDTH(DATA_WIDTH),
    .CHUNK_WIDTH(CHUNK_WIDTH)
  ) PriorityRegisterBlock_SBRX_sva_inst (
    .lclk                (lclk),
    .sys_rst             (sys_rst),
    .completion_pkt_data (completion_pkt_data),
    .sync_fifo_data      (sync_fifo_data),
    .request_pkt_data    (request_pkt_data),
    .completion_pkt_empty(completion_pkt_empty),
    .sync_fifo_empty     (sync_fifo_empty),
    .request_pkt_empty   (request_pkt_empty),
    .active_flag         (active_flag),
    .avail_credit        (avail_credit),
    .lp_clk_ack          (lp_clk_ack),
    .pl_cfg              (reg_out),
    .pl_cfg_vld          (data_valid),
    .completion_rd_en    (completion_rd_en),
    .sync_rd_en          (sync_rd_en),
    .request_rd_en       (request_rd_en),
    .credit_decr         (credit_decr),
    .clk_hs_start        (clk_hs_start)
  );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual PriorityRegisterBlock_SBRX_if#(DATA_WIDTH, CHUNK_WIDTH))::set(
        null, "uvm_test_top", "PRIORITYREGISTERBLOCK_SBRX_VIF", PriorityRegisterBlock_SBRX_if_inst);
    run_test("PriorityRegisterBlock_SBRX_base_test");
  end
endmodule
