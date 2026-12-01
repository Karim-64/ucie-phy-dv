`timescale 1ns/1ps
module fifo_bfm (
    input  logic clk,
    input  logic rst_n,
    input  logic data_marker_in,  // asserted by the testbench
    input  logic fifo_wr,         // asserted by the testbench
    input  logic fifo_rd,         // asserted by the FSM

    output logic empty_flag,      // driven to the FSM
    output logic data_marker_out  // driven to the FSM
);

  // Store only the data_marker bit per queued 64-bit word (FWFT contract)
  bit   fifo_mem [$];
  logic empty_q;
  logic head_marker;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      fifo_mem.delete();
      empty_q     <= 1'b1;
      head_marker <= 1'b0;
    end else begin
      if (fifo_rd && !empty_q) begin
        void'(fifo_mem.pop_front());
      end
      if (fifo_wr) begin
        fifo_mem.push_back(data_marker_in);
      end

      empty_q     <= (fifo_mem.size() == 0);
      head_marker <= (fifo_mem.size() > 0) ? fifo_mem[0] : 1'b0;
    end
  end

  assign empty_flag      = empty_q;
  assign data_marker_out = empty_q ? 1'b0 : head_marker;

  // Catch illegal read when FIFO is empty
  assert property (@(posedge clk) disable iff (!rst_n) !(fifo_rd && empty_flag))
    else $error("[fifo_bfm] Underflow: fifo_rd asserted while empty_flag == 1");

endmodule
