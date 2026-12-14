module VALTRAIN_Generator_bfm (
  input  logic clk,
  input  logic VALTRAIN_EN,
  output logic Done_1
);
  int counter;
  always @(posedge clk) begin
    if (VALTRAIN_EN !== 1'b1) begin
      counter <= 0;
      Done_1  <= 1'b0;
    end else begin
      Done_1 <= (counter == 1023);
      counter <= counter + 1;
    end
  end
endmodule