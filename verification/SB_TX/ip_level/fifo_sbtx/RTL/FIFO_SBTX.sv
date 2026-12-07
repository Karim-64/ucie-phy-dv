module FIFO_SBTX #(parameter FIFO_WIDTH=64)
(
    input  logic clk, rst_n,
    input  logic wr_en, rd_en,
    input  logic [FIFO_WIDTH-1:0] data_in,
    input  logic Data_Marker, Reg_Acc_Marker, Reg_Acc_Data_Marker, Comp_Marker, Req_Resp_Marker,

    output logic [FIFO_WIDTH-1:0] data_out,
    output logic Data_Marker_Out, Reg_Acc_Marker_Out, Reg_Acc_Data_Marker_Out, Comp_Marker_Out,
    output logic empty, rd_ack
);

// Internal FIFOs widths & depths to handle markers and data
localparam COMP_FIFO_WIDTH         = FIFO_WIDTH + 2; // {Data_Marker, Comp_Marker, data_in}
localparam REQ_RESP_FIFO_WIDTH     = FIFO_WIDTH + 1; // {Data_Marker, data_in}
localparam RAR_FIFO_WIDTH          = FIFO_WIDTH + 3; // {Data_Marker, Reg_Acc_Marker, Reg_Acc_Data_Marker, data_in}

localparam COMPLETION_FIFO_DEPTH   = 2;

localparam REQ_RESP_FIFO_DEPTH     = 2;
localparam RAR_MESSAGES_FIFO_DEPTH = 64;

typedef enum logic [1:0] {
    SEL_COMP     = 2'b00,
    SEL_REQ_RESP = 2'b01,
    SEL_RAR      = 2'b10
} fifo_sel_t;

// Internal signals
logic comp_wr_en, req_resp_wr_en, rar_wr_en;
logic comp_rd_en, req_resp_rd_en, rar_rd_en;
logic comp_empty, req_resp_empty, rar_empty;
logic comp_rd_ack, req_resp_rd_ack, rar_rd_ack;
logic comp_head_dm, req_resp_head_dm, rar_head_dm;

logic [COMP_FIFO_WIDTH-1:0]     comp_data_out;
logic [REQ_RESP_FIFO_WIDTH-1:0] req_resp_data_out;
logic [RAR_FIFO_WIDTH-1:0]      rar_data_out;

fifo_sel_t wr_sel, wr_lock_sel;
logic      wr_lock;

fifo_sel_t rd_sel, rd_lock_sel, rd_sel_q;
logic      rd_lock, sel_head_dm;

// FIFOs
FIFO_SBTX_Memory #(.FIFO_WIDTH(COMP_FIFO_WIDTH), .FIFO_DEPTH(COMPLETION_FIFO_DEPTH)) completion_fifo (
    .clk              (clk),
    .rst_n            (rst_n),
    .wr_en            (comp_wr_en),
    .rd_en            (comp_rd_en),
    .data_in          ({Data_Marker, Comp_Marker, data_in}),
    .data_out         (comp_data_out),
    .head_data_marker (comp_head_dm),
    .empty            (comp_empty),
    .rd_ack           (comp_rd_ack)
);

FIFO_SBTX_Memory #(.FIFO_WIDTH(REQ_RESP_FIFO_WIDTH), .FIFO_DEPTH(REQ_RESP_FIFO_DEPTH)) req_resp_fifo (
    .clk              (clk),
    .rst_n            (rst_n),
    .wr_en            (req_resp_wr_en),
    .rd_en            (req_resp_rd_en),
    .data_in          ({Data_Marker, data_in}),
    .data_out         (req_resp_data_out),
    .head_data_marker (req_resp_head_dm),
    .empty            (req_resp_empty),
    .rd_ack           (req_resp_rd_ack)
);

FIFO_SBTX_Memory #(.FIFO_WIDTH(RAR_FIFO_WIDTH), .FIFO_DEPTH(RAR_MESSAGES_FIFO_DEPTH)) rar_messages_fifo (
    .clk              (clk),
    .rst_n            (rst_n),
    .wr_en            (rar_wr_en),
    .rd_en            (rar_rd_en),
    .data_in          ({Data_Marker, Reg_Acc_Marker, Reg_Acc_Data_Marker, data_in}),
    .data_out         (rar_data_out),
    .head_data_marker (rar_head_dm),
    .empty            (rar_empty),
    .rd_ack           (rar_rd_ack)
);

// Write demux
always_comb begin
    if (wr_lock) 
        wr_sel = wr_lock_sel;
    else if (Comp_Marker) 
        wr_sel = SEL_COMP;
    else if (Req_Resp_Marker) 
        wr_sel = SEL_REQ_RESP;
    else 
        wr_sel = SEL_RAR;
end

assign comp_wr_en     = wr_en && (wr_sel == SEL_COMP);
assign req_resp_wr_en = wr_en && (wr_sel == SEL_REQ_RESP);
assign rar_wr_en      = wr_en && (wr_sel == SEL_RAR);

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        wr_lock     <= 1'b0;
        wr_lock_sel <= SEL_RAR;
    end else if (wr_en) begin
        if (wr_lock) 
            wr_lock <= 1'b0;
        else if (Data_Marker) begin
            wr_lock     <= 1'b1;
            wr_lock_sel <= wr_sel;
        end
    end
end

// Priority handling logic (1: completion, 2: req_resp, 3: rar_messages)
always_comb begin
    if (rd_lock) begin
        rd_sel = rd_lock_sel;
    end else if (!comp_empty) begin
        rd_sel = SEL_COMP;
    end else if (!req_resp_empty) begin
        rd_sel = SEL_REQ_RESP;
    end else begin
        rd_sel = SEL_RAR;
    end
end

always_comb begin
    if (rd_lock) begin
        case (rd_lock_sel)
            SEL_COMP:     empty = comp_empty;
            SEL_REQ_RESP: empty = req_resp_empty;
            default:      empty = rar_empty;
        endcase
    end else 
        empty = comp_empty && req_resp_empty && rar_empty;
end

assign comp_rd_en     = rd_en && (rd_sel == SEL_COMP);
assign req_resp_rd_en = rd_en && (rd_sel == SEL_REQ_RESP);
assign rar_rd_en      = rd_en && (rd_sel == SEL_RAR);

always_comb begin
    case (rd_sel)
        SEL_COMP:     sel_head_dm = comp_head_dm;
        SEL_REQ_RESP: sel_head_dm = req_resp_head_dm;
        default:      sel_head_dm = rar_head_dm;
    endcase
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        rd_lock     <= 1'b0;
        rd_lock_sel <= SEL_RAR;
        rd_sel_q    <= SEL_RAR;
    end else if (rd_en && !empty) begin
        rd_sel_q <= rd_sel;
        if (rd_lock) begin
            rd_lock <= 1'b0;
        end else if (sel_head_dm) begin
            rd_lock     <= 1'b1;
            rd_lock_sel <= rd_sel;
        end
    end
end

// Read mux
assign rd_ack = comp_rd_ack || req_resp_rd_ack || rar_rd_ack;

always_comb begin
    data_out                = '0;
    Data_Marker_Out         = 1'b0;
    Reg_Acc_Marker_Out      = 1'b0;
    Reg_Acc_Data_Marker_Out = 1'b0;
    Comp_Marker_Out         = 1'b0;

    case (rd_sel_q)
        SEL_COMP:     {Data_Marker_Out, Comp_Marker_Out, data_out}                                  = comp_data_out;
        SEL_REQ_RESP: {Data_Marker_Out, data_out}                                                   = req_resp_data_out;
        SEL_RAR:      {Data_Marker_Out, Reg_Acc_Marker_Out, Reg_Acc_Data_Marker_Out, data_out}      = rar_data_out;
        default:      data_out                                                                      = '0;
    endcase
end
endmodule