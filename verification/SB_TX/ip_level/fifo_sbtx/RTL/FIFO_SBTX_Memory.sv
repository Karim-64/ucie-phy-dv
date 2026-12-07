`timescale 1ns/1ps

module FIFO_SBTX_Memory #(parameter FIFO_WIDTH=64, FIFO_DEPTH=64)
(
    input  logic clk, rst_n,
    input  logic wr_en, rd_en,
    input  logic [FIFO_WIDTH-1:0] data_in,

    output logic [FIFO_WIDTH-1:0] data_out,
    output logic head_data_marker,
    output logic empty, rd_ack
);

localparam ADDR_WIDTH = $clog2(FIFO_DEPTH);
localparam PTR_WIDTH  = ADDR_WIDTH + 1; // extra wrap bit for empty comparison

// FIFO memory and pointers
logic [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
logic [PTR_WIDTH-1:0]  wr_ptr, rd_ptr;

// FIFO status signals
assign empty            = (wr_ptr == rd_ptr);
assign head_data_marker = empty ? 1'b0 : mem[rd_ptr[ADDR_WIDTH-1:0]][FIFO_WIDTH-1];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        wr_ptr   <= '0;
        rd_ptr   <= '0;
        data_out <= '0;
        rd_ack   <= 1'b0;
    end else begin
        // Write operation
        if (wr_en) begin
            mem[wr_ptr[ADDR_WIDTH-1:0]] <= data_in;
            wr_ptr <= wr_ptr + 1'b1;
        end

        // Read operation
        if (rd_en && !empty) begin
            data_out <= mem[rd_ptr[ADDR_WIDTH-1:0]];
            rd_ptr   <= rd_ptr + 1'b1;
            rd_ack   <= 1'b1;
        end else begin
            rd_ack   <= 1'b0;
        end
    end
end

endmodule
