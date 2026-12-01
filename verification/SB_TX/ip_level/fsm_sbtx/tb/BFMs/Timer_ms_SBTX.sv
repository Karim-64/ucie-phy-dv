`timescale 1ns/1ps
module Timer_ms_SBTX #(parameter CLK_FREQ_HZ = 800_000_000 ,FACTOR = 1000)
(
    input  logic  clk  ,                     // Clock input
    input  logic  rst_n,                     // Active-low reset
    input  logic  start,                     // Start signal
    output logic  alarm,patt_alarm           // Alarm asserted after 1ms
);

localparam int COUNT_MAX = (CLK_FREQ_HZ / FACTOR);  // Number of clock cycles for 1ms
logic [$clog2(COUNT_MAX)-1:0] count;    

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        count <= '0;
    end else if (!start) begin
        count <= '0;
    end else if (count == COUNT_MAX - 1) begin
        count <= '0;
    end else begin
        count <= count + 1'b1;
    end
end

assign alarm      = start && (count == COUNT_MAX - 1);
assign patt_alarm = start && (count == COUNT_MAX - 32);
endmodule