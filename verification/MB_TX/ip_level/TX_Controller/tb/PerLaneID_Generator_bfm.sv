module PerLaneID_Generator_bfm (
  input  logic clk,
  input  logic perlaneid_en,
  output logic done_3
);
  int counter;
  always @(posedge clk) begin
    if (perlaneid_en !== 1'b1) begin
      counter <= 0;
      done_3  <= 1'b0;
    end else begin
      done_3 <= (counter == 2047);
      counter <= counter + 1;
    end
  end
endmodule