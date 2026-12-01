interface PriorityRegisterBlock_SBRX_if #(
  parameter DATA_WIDTH = 64,
  parameter CHUNK_WIDTH = 32
) (input logic lclk);
  wire logic sys_rst;
  wire logic [(DATA_WIDTH+1)-1:0] completion_pkt_data;
  wire logic [(DATA_WIDTH+1)-1:0] sync_fifo_data;
  wire logic [(DATA_WIDTH+1)-1:0] request_pkt_data;
  wire logic completion_pkt_empty;
  wire logic sync_fifo_empty;
  wire logic request_pkt_empty;
  wire logic active_flag;
  wire logic avail_credit;
  wire logic lp_clk_ack;

  wire logic [CHUNK_WIDTH-1:0] pl_cfg;
  wire logic pl_cfg_vld;
  wire logic completion_rd_en;
  wire logic sync_rd_en;
  wire logic request_rd_en;
  wire logic credit_decr;
  wire logic clk_hs_start;

  clocking drv_cb @(posedge lclk);
    // signals driven by the driver
    output sys_rst;
    output completion_pkt_data;
    output sync_fifo_data;
    output request_pkt_data;
    output completion_pkt_empty;
    output sync_fifo_empty;
    output request_pkt_empty;
    output active_flag;
    output avail_credit;
    output lp_clk_ack;
  endclocking

  clocking mon_cb @(posedge lclk);
    // signals sampled by the monitor
    input pl_cfg;
    input pl_cfg_vld;
    input completion_rd_en;
    input sync_rd_en;
    input request_rd_en;
    input credit_decr;
    input clk_hs_start;
  endclocking
endinterface
