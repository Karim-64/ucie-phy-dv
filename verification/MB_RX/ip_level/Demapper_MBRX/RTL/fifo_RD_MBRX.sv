module fifo_rd_MBRX #(parameter P_SIZE = 4)
  (
   input  logic                   r_clk,              // read domian operating clock
   input  logic                   r_rstn,             // read domian active low reset 
   input  logic                   r_inc,              // read Enable 
   input  logic   [P_SIZE-1:0]    sync_wr_ptr,        // synced gray coded write pointer         
   output logic   [P_SIZE-2:0]    rd_addr,            // generated binary read address
   output logic                   empty,              // fifo empty flag
   output logic [P_SIZE-1:0]      gray_rd_ptr         // generated gray coded read address
);

logic [P_SIZE-1:0]  rd_ptr ;
integer i;

// FIX >>> value the binary pointer will have after this clock edge (a read removes 4 words)
logic [P_SIZE-1:0]  rd_ptr_nxt ;
assign rd_ptr_nxt = (!empty && r_inc) ? (rd_ptr + 4) : rd_ptr ;

// increment binary pointer
always_ff @(posedge r_clk or negedge r_rstn)
begin

    if(!r_rstn) begin
    rd_ptr <= 0 ;
    end
    else if (!empty && r_inc) begin
    rd_ptr <= rd_ptr + 4;
    end

 end


// generation of read address
assign rd_addr = rd_ptr[P_SIZE-2:0];

// converting binary read pointer to gray coded
always @(posedge r_clk or negedge r_rstn)
begin
 if(!r_rstn)
   begin
    gray_rd_ptr <= 0 ;
   end
 else 
  begin
   // FIX >>> gray code is registered from the NEXT pointer, so gray_rd_ptr (and empty) update
   //         in the same clock edge as rd_ptr, not one cycle later.
   gray_rd_ptr[P_SIZE-1]<=rd_ptr_nxt[P_SIZE-1];
   for(i=P_SIZE-2;i>=0;i=i-1)
   gray_rd_ptr[i]<=rd_ptr_nxt[i+1]^rd_ptr_nxt[i];

   // ORIGINAL (buggy, commented out): gray code taken from the CURRENT pointer -> one cycle late
   // gray_rd_ptr[P_SIZE-1]<=rd_ptr[P_SIZE-1];
   // for(i=P_SIZE-2;i>=0;i=i-1)
   // gray_rd_ptr[i]<=rd_ptr[i+1]^rd_ptr[i];
  end
 end


// // generation of empty flag (word granularity, overrun aware)
// //   avail = words the read side believes are stored = (synced write ptr - read ptr), 5-bit modulo 32
// //   avail == 0           : pointers met                         -> empty
// //   avail in 1..DEPTH    : at least one word written            -> not empty
// //   avail > DEPTH        : read pointer is AHEAD of write ptr   -> empty (overrun, e.g. rd=4, wr=2)
// function automatic logic [P_SIZE-1:0] gray2bin (input logic [P_SIZE-1:0] g);
//     logic [P_SIZE-1:0] b;
//     b[P_SIZE-1] = g[P_SIZE-1];
//     for (int k = P_SIZE-2; k >= 0; k--)
//         b[k] = b[k+1] ^ g[k];
//     return b;
// endfunction

// localparam logic [P_SIZE-1:0] DEPTH_W = P_SIZE'(1) << (P_SIZE-1);   // 16 for P_SIZE = 5

// logic [P_SIZE-1:0] wr_bin_sync, avail;
// assign wr_bin_sync = gray2bin(sync_wr_ptr);
// assign avail       = wr_bin_sync - rd_ptr;                 // must stay P_SIZE bits wide
// assign empty       = (avail == '0) || (avail > DEPTH_W);

// ORIGINAL (equality only, cannot see rd ahead of wr):
assign empty = (sync_wr_ptr == gray_rd_ptr) ;

endmodule