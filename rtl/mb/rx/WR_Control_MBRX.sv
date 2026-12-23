import Universal_pkg ::* ; 

module WR_Control_MBRX #(parameter W_D_SIZE=128, parameter WIDTH_DEGRADE_LENGTH=3)
(
input  logic                 CLK,R_RST_n                , // MB CLK
input  logic [W_D_SIZE-1:0]  Ip_Bytes                   , // Data Lanes to be sent to the D2D
input  logic                 EN                         ,    
input  logic                 Deser_Done                 , // signal that indicate that Data was Deserialized 
input  logic [WIDTH_DEGRADE_LENGTH-1:0] Width_Degrade   , // (011->all lanes Operational, 001->7:0(Least Significant Lanes Operational), 010->15:8 (Most Significant Lanes Operational))
input  logic                 Width_Degrade_Update       , // new Width_Degrade is stable -> flush/abort any in-progress frame
output logic                 WR_EN                      , // FIFO Write Enable & Data
output logic [W_D_SIZE-1:0]  WR_DATA                    
);

//-------------------Internal Signals-----------------------//
logic [63:0] back_reg;   // to back the first 8 byte when width degrade is applied
logic [WIDTH_DEGRADE_LENGTH-1:0] wd_reg;   // <<< NEW: sampled Width_Degrade, used by the whole block
//---------------------------------------------------------//

typedef enum logic {
   First_Frame  = 1'b0,
   Second_Frame = 1'b1
} state_t;
state_t current_state, next_state;

//-------------------Width_Degrade sampling----------------//  // <<< NEW

logic [2:0] frame_count;
logic processing_test;

always_ff @(posedge CLK or negedge R_RST_n) begin
    if (!R_RST_n) begin
        frame_count     <= 0;
      //   processing_test <= 0;
    end
    else if (EN && Deser_Done) begin

        if (wd_reg == 3'b011) begin
            // Normal width: one transfer = one frame
            if (frame_count == 3'd3) begin
                frame_count     <= 0;
               //  processing_test <= 0;
            end
            else begin
                frame_count     <= frame_count + 1'b1;
               //  processing_test <= 1;
            end
        end
        else if (wd_reg == 3'b010 || wd_reg == 3'b001) begin
            // Degraded width: count only completed frame pairs
            if (frame_count == 3'd7) begin
                frame_count     <= 0;
               //  processing_test <= 0;
            end
            else begin
                frame_count     <= frame_count + 1'b1;
               //  processing_test <= 1;
            end
        end
    end
end

assign processing_test = (frame_count != 0);


always_ff @(posedge CLK or negedge R_RST_n) begin
   if (!R_RST_n) begin
      wd_reg <= 3'b011;                       // reset value is an assumption (not in the spec)
   end else if (Width_Degrade_Update && !processing_test) begin
      wd_reg <= Width_Degrade;                // sample only when the update is high
   end
end
//---------------------------------------------------------//

//-------------------FSM-----------------------------------//

always_ff @(posedge CLK or negedge R_RST_n) begin //**********states_transition************//
   if (!R_RST_n) begin
      current_state <= First_Frame;
   end else begin
      current_state <= next_state;
   end
end

always_comb begin
   case (current_state)
         First_Frame: begin
            if (EN && Deser_Done) begin
               if (wd_reg == 3'b001 || wd_reg == 3'b010) begin         // <<< CHANGED: wd_reg instead of Width_Degrade, (wd_reg == 3'b001 || wd_reg == 3'b010) only
                  next_state = Second_Frame;
               end else begin
                  next_state = current_state;
               end
            end else begin
               next_state = current_state;
            end
         end

         Second_Frame: begin
            if (EN && Deser_Done) begin
               next_state = First_Frame;
            end else begin
               next_state = current_state;
            end
         end
   endcase
end

always_ff @(posedge CLK or negedge R_RST_n) begin //**********outputs_transition************//
   if (!R_RST_n) begin
      WR_EN   <= 'b0;
      back_reg <= 'b0;
      WR_DATA <= 'b0;
   end else if (current_state == First_Frame) begin
      WR_EN <= 1'b0;
         back_reg <= '0;

      if (EN && Deser_Done) begin
            if (wd_reg == 3'b001)
               back_reg <= Ip_Bytes[63:0];

            else if (wd_reg == 3'b010)
               back_reg <= Ip_Bytes[127:64];

            else if (wd_reg == 3'b011) begin
               WR_EN   <= 1'b1;
               WR_DATA <= Ip_Bytes;
            end
      end
   end else if (current_state == Second_Frame) begin
      if (EN && Deser_Done) begin
         WR_EN <= 1'b1;
         if (wd_reg == 3'b001)                     // <<< CHANGED: wd_reg
            WR_DATA <= {Ip_Bytes[63:0], back_reg};
         else
            WR_DATA <= {Ip_Bytes[127:64], back_reg};
      end
   end
end

//------------------------------------------------------------------//

endmodule
