module fifo_wr_SBTX #(parameter P_SIZE = 7)
(
   input  logic                  w_clk      ,         // write domian operating clock
   input  logic                  w_rstn     ,         // write domian active low reset 
   input  logic                  w_inc      ,         // write Enable
   input  logic   [P_SIZE-1:0]   sync_rd_ptr,         // synced gray coded read pointer         
   output logic   [P_SIZE-2:0]   w_addr     ,         // generated binary write address
   output logic   [P_SIZE-1:0]   gray_w_ptr ,         // generated gray coded write address
   output logic                  full                 // fifo full flag
);

logic [P_SIZE-1:0] w_ptr;
logic [P_SIZE-1:0] w_ptr_next;
logic [P_SIZE-1:0] gray_w_ptr_next;

// Compute next binary & Gray pointers combinationally so gray_w_ptr stays
// aligned with w_ptr on every clock edge (no 1-cycle lag on full).
assign w_ptr_next      = w_ptr + ((!full && w_inc) ? {{(P_SIZE-1){1'b0}}, 1'b1} : '0);
assign gray_w_ptr_next = (w_ptr_next >> 1) ^ w_ptr_next;

always_ff @(posedge w_clk or negedge w_rstn) begin
  if (!w_rstn) begin
    w_ptr      <= '0;
    gray_w_ptr <= '0;
  end else begin
    w_ptr      <= w_ptr_next;
    gray_w_ptr <= gray_w_ptr_next;
  end
end

// generation of write address
assign w_addr = w_ptr[P_SIZE-2:0];

// generation of full flag
assign full = (sync_rd_ptr[P_SIZE-1]   != gray_w_ptr[P_SIZE-1] &&
               sync_rd_ptr[P_SIZE-2]   != gray_w_ptr[P_SIZE-2] &&
               sync_rd_ptr[P_SIZE-3:0] == gray_w_ptr[P_SIZE-3:0]);

endmodule
