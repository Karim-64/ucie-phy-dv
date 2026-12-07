
module fifo_rd_SBTX #(parameter P_SIZE = 7)
  (
   input  logic                     r_clk      ,        // read domian operating clock
   input  logic                     r_rstn     ,        // read domian active low reset 
   input  logic                     r_inc      ,        // read Enable 
   input  logic  [P_SIZE-1:0]       sync_wr_ptr,        // synced gray coded write pointer         
   output logic  [P_SIZE-2:0]       rd_addr    ,        // generated binary read address
   output logic                     empty      ,        // fifo empty flag
   output logic  [P_SIZE-1:0]       gray_rd_ptr         // generated gray coded read address
);

logic [P_SIZE-1:0] rd_ptr;
logic [P_SIZE-1:0] rd_ptr_next;
logic [P_SIZE-1:0] gray_rd_ptr_next;

// Compute next binary & Gray pointers combinationally so gray_rd_ptr stays
// aligned with rd_ptr on every clock edge (no 1-cycle lag on empty).
assign rd_ptr_next      = rd_ptr + ((!empty && r_inc) ? {{(P_SIZE-1){1'b0}}, 1'b1} : '0);
assign gray_rd_ptr_next = (rd_ptr_next >> 1) ^ rd_ptr_next;

always_ff @(posedge r_clk or negedge r_rstn) begin
  if (!r_rstn) begin
    rd_ptr      <= '0;
    gray_rd_ptr <= '0;
  end else begin
    rd_ptr      <= rd_ptr_next;
    gray_rd_ptr <= gray_rd_ptr_next;
  end
end

// generation of read address
assign rd_addr = rd_ptr[P_SIZE-2:0];

// generation of empty flag
assign empty = (sync_wr_ptr == gray_rd_ptr);

endmodule

