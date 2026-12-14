module Byte_Mapper_bfm (
  input  logic clk,
  input  logic byte_map_en,
  input  logic [1:0] width_degrade_LTSM_Synch,
  output logic done_2
);
  int unsigned counter;

  always @(posedge clk) begin
    if (byte_map_en !== 1'b1) begin
      counter <= 0;
      done_2  <= 1'b0;
    end else begin
      // Pulse Done_2 once when the selected-width chunk completes.
      case (width_degrade_LTSM_Synch)
        2'b01, 2'b10: begin
          done_2 <= (counter == 63);
          counter <= counter + 1;
        end
        2'b11: begin
          done_2 <= (counter == 31);
          counter <= counter + 1;
        end
        default: begin
          counter <= 0;
          done_2 <= 1'b0;
        end
      endcase
    end
  end
endmodule
