`timescale 1ns/1ns
module tb_top();
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import async_fifo_mbtx_pkg::*;     // ASSUMED package name; must export DATA_WIDTH (bytes, = 64)

  // Write clock (lclk) and read clock (MB_CLK): asynchronous, equal period by default.
  // Change the ratio / phase here (or via plusargs below) for the VR-CDC reruns.
  bit lclk;
  bit MB_CLK;

  real lclk_half   = 1.0;
  real mbclk_half  = 1.0;
  real mbclk_phase = 0.0;

  initial begin
    void'($value$plusargs("LCLK_HALF_NS=%f",   lclk_half));
    void'($value$plusargs("MB_HALF_NS=%f",  mbclk_half));
    void'($value$plusargs("MB_PHASE_NS=%f", mbclk_phase));
    fork
      begin lclk = 0;  
       forever 
        #(lclk_half)  lclk   = ~lclk;   
      end
      begin 
        MB_CLK = 0; 
        #(mbclk_phase); forever #(mbclk_half) MB_CLK = ~MB_CLK;
      end
    join_none
  end

  // Interface instantiation
  async_fifo_mbtx_if #(.DATA_WIDTH(DATA_WIDTH))
      async_fifo_mbtx_if_inst (.lclk(lclk), .MB_CLK(MB_CLK));

  // DUT instantiation (module name as in the RTL file: Async_FIFO, depth 4)
  Async_FIFO #(
    .DATA_WIDTH(DATA_WIDTH),
    .FIFO_DEPTH(4)
  ) dut (
    .lclk          (async_fifo_mbtx_if_inst.lclk),
    .lclk_RST      (async_fifo_mbtx_if_inst.lclk_RST),
    .MB_CLK        (async_fifo_mbtx_if_inst.MB_CLK),
    .rst_n         (async_fifo_mbtx_if_inst.rst_n),
    .lp_valid      (async_fifo_mbtx_if_inst.lp_valid),
    .lp_irdy       (async_fifo_mbtx_if_inst.lp_irdy),
    .wr_en         (async_fifo_mbtx_if_inst.wr_en),
    .lp_data       (async_fifo_mbtx_if_inst.lp_data),
    .RD_EN         (async_fifo_mbtx_if_inst.RD_EN),
    .lp_data_Synch (async_fifo_mbtx_if_inst.lp_data_Synch),
    .FULL          (async_fifo_mbtx_if_inst.FULL),
    .EMPTY         (async_fifo_mbtx_if_inst.EMPTY)
  );

  // Bind assertions to DUT (internal names from the RTL)
  bind Async_FIFO
    async_fifo_mbtx_assertions #(
      .DATA_BITS(DATA_WIDTH*8)
    ) u_async_fifo_mbtx_sva (
      .lclk          (lclk),
      .MB_CLK        (MB_CLK),
      .lclk_RST      (lclk_RST),
      .rst_n         (rst_n),
      .lp_valid      (lp_valid),
      .lp_irdy       (lp_irdy),
      .wr_en         (wr_en),
      .lp_data       (lp_data),
      .RD_EN         (RD_EN),
      .lp_data_Synch (lp_data_Synch),
      .FULL          (FULL),
      .EMPTY         (EMPTY),

      .wr_ptr        (wr_ptr_bin),
      .wr_ptr_gray   (wr_ptr_gray),
      .rd_ptr        (rd_ptr_bin),
      .rd_ptr_gray   (rd_ptr_gray),
      .wr_gray_sync1 (wr_ptr_gray_sync1),
      .wr_gray_sync2 (wr_ptr_gray_sync2),
      .rd_gray_sync1 (rd_ptr_gray_sync1),
      .rd_gray_sync2 (rd_ptr_gray_sync2),

      .mem0          (FIFO_Mem[0]),
      .mem1          (FIFO_Mem[1]),
      .mem2          (FIFO_Mem[2]),
      .mem3          (FIFO_Mem[3])
    );

  // Config DB & test start
  initial begin
    uvm_config_db#(virtual async_fifo_mbtx_if#(DATA_WIDTH))::set(
        null, "uvm_test_top", "ASYNC_FIFO_MBTX_VIF", async_fifo_mbtx_if_inst);
    run_test();
  end
endmodule