`ifndef ASYNC_FIFO_MBRX_ASSERTIONS_SV
`define ASYNC_FIFO_MBRX_ASSERTIONS_SV

module async_fifo_mbrx_assertions #(
    parameter int W_D_SIZE       = 128,
    parameter int R_D_SIZE_Bytes = 64,
    parameter int F_DEPTH        = 16,
    parameter int P_SIZE         = 5
)(
    input logic                          i_w_clk,
    input logic                          i_w_rstn,
    input logic                          i_w_inc,
    input logic [W_D_SIZE-1:0]           i_w_data,
    input logic                          i_r_clk,
    input logic                          i_r_rstn,
    input logic                          i_r_inc,
    input logic [R_D_SIZE_Bytes-1:0][7:0] o_r_data,
    input logic                          o_full,
    input logic                          o_empty,
    input logic [P_SIZE-2:0]             w_addr,
    input logic [P_SIZE-2:0]             r_addr,
    input logic [P_SIZE-1:0]             gray_w_ptr,
    input logic [P_SIZE-1:0]             gray_rd_ptr,
    input logic [P_SIZE-1:0]             w2r_ptr,
    input logic [P_SIZE-1:0]             r2w_ptr
);

    timeunit 1ns;
    timeprecision 1ps;

    localparam logic [P_SIZE-2:0] ADDR_MASK = (1 << (P_SIZE-1)) - 1;

    wire wr_acc = (i_w_inc === 1'b1 && o_full === 1'b0);
    wire rd_acc = (i_r_inc === 1'b1 && o_empty === 1'b0);

    bit ptrs_synced = 0;
    always @(negedge i_w_rstn) begin
        if (i_r_rstn !== 1'b0) begin
            ptrs_synced = 0;
        end
    end

    always @(negedge i_r_rstn) begin
        if (i_w_rstn !== 1'b0) begin
            ptrs_synced = 0;
        end
    end

    always @(i_w_rstn or i_r_rstn) begin
        if (i_w_rstn === 1'b0 && i_r_rstn === 1'b0) begin
            ptrs_synced = 1;
        end
    end

    function automatic logic [4:0] gray2bin(input logic [4:0] g);
        logic [4:0] b;
        b[4] = g[4];
        for (int k = 3; k >= 0; k--) begin
            b[k] = b[k+1] ^ g[k];
        end
        return b;
    endfunction

    wire [4:0] wr_ptr = gray2bin(gray_w_ptr);
    wire [4:0] rd_ptr = gray2bin(gray_rd_ptr);

    wire [4:0] avail = gray2bin(w2r_ptr) - rd_ptr;
    wire [4:0] used = wr_ptr - gray2bin(r2w_ptr);
    wire       rst_off = (i_w_rstn !== 1'b1) || (i_r_rstn !== 1'b1);

    always_comb begin
        if (i_w_rstn === 1'b0) begin
            wr_ptr_reset_as: assert final (w_addr === '0)
                else $error("[ASSERTION_ERROR] write address reset failed");
            wr_gray_reset_as: assert final (gray_w_ptr === '0)
                else $error("[ASSERTION_ERROR] write Gray pointer reset failed");
            wr_r2w_reset_as: assert final (r2w_ptr === '0)
                else $error("[ASSERTION_ERROR] write r2w pointer reset failed");

            full_w_reset_as: assert final (o_full === 1'b0)
                else $error("[ASSERTION_ERROR] o_full after reset failed");
        end

        if (i_r_rstn === 1'b0) begin
            rd_ptr_reset_as: assert final (r_addr === '0)
                else $error("[ASSERTION_ERROR] read address reset failed");
            rd_gray_reset_as: assert final (gray_rd_ptr === '0)
                else $error("[ASSERTION_ERROR] read Gray pointer reset failed");
            rd_w2r_reset_as: assert final (w2r_ptr === '0)
                else $error("[ASSERTION_ERROR] read w2r pointer reset failed");
            empty_r_reset_as: assert final (o_empty === 1'b1)
                else $error("[ASSERTION_ERROR] o_empty after reset failed");
        end

        if (i_w_rstn === 1'b0 && i_r_rstn === 1'b0) begin
            full_reset_as: assert final (o_full === 1'b0)
                else $error("[ASSERTION_ERROR] o_full after reset failed");
            empty_reset_as: assert final (o_empty === 1'b1)
                else $error("[ASSERTION_ERROR] o_empty after reset failed");
            data_reset_as: assert final (o_r_data === '0)
                else $error("[ASSERTION_ERROR] o_r_data after reset failed");
        end

    end

    property write_pointer_increment;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        wr_acc |=> (w_addr === (($past(w_addr) + 1'b1) & ADDR_MASK));
    endproperty
    write_pointer_increment_as: assert property(write_pointer_increment)
        else $error("[ASSERTION_ERROR] write_pointer_increment failed");
    cover property(write_pointer_increment);

    property write_pointer_hold;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        (!wr_acc) |=> $stable(w_addr);
    endproperty
    write_pointer_hold_as: assert property(write_pointer_hold)
        else $error("[ASSERTION_ERROR] write_pointer_hold failed (i_w_inc/o_full gating)");
    cover property(write_pointer_hold);

    property write_pointer_wrap;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        (w_addr === ADDR_MASK && wr_acc) |=> (w_addr === '0);
    endproperty
    write_pointer_wrap_as: assert property(write_pointer_wrap)
        else $error("[ASSERTION_ERROR] write_pointer_wrap failed");
    cover property(write_pointer_wrap);

    property wr_gray_one_bit;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        $countones(gray_w_ptr ^ $past(gray_w_ptr)) <= 1;
    endproperty
    wr_gray_one_bit_as: assert property(wr_gray_one_bit)
        else $error("[ASSERTION_ERROR] wr Gray pointer changed by more than one bit");
    cover property(wr_gray_one_bit);

    property read_pointer_increment;
        @(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
        rd_acc |=> (r_addr === (($past(r_addr) + 4) & ADDR_MASK));
    endproperty
    read_pointer_increment_as: assert property(read_pointer_increment)
        else $error("[ASSERTION_ERROR] read_pointer_increment failed");
    cover property(read_pointer_increment);

    property read_pointer_hold;
        @(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
        (!rd_acc) |=> $stable(r_addr);
    endproperty
    read_pointer_hold_as: assert property(read_pointer_hold)
        else $error("[ASSERTION_ERROR] read_pointer_hold failed (i_r_inc/o_empty gating)");
    cover property(read_pointer_hold);

    property read_pointer_wrap;
        @(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
        (r_addr === ADDR_MASK - 3 && rd_acc) |=> (r_addr === '0);
    endproperty
    read_pointer_wrap_as: assert property(read_pointer_wrap)
        else $error("[ASSERTION_ERROR] read_pointer_wrap failed");
    cover property(read_pointer_wrap);

    property full_equals_used;
        @(posedge i_w_clk) disable iff (rst_off)
        (o_full === (used == 5'h10));
    endproperty
    full_equals_used_as: assert property (full_equals_used)
        else $error("full != (used == 16): used=%0d o_full=%b", used, o_full);
    cover property (full_equals_used);

    property full_flag_correct;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        (o_full === ((r2w_ptr[P_SIZE-1] != gray_w_ptr[P_SIZE-1]) &&
                     (r2w_ptr[P_SIZE-2] != gray_w_ptr[P_SIZE-2]) &&
                     (r2w_ptr[P_SIZE-3:0] == gray_w_ptr[P_SIZE-3:0])));
    endproperty
    full_flag_correct_as: assert property(full_flag_correct)
        else $error("[ASSERTION_ERROR] full_flag_correct failed");
    cover property(full_flag_correct);

    property empty_equals_avail;
        @(posedge i_r_clk) disable iff (rst_off)
        (o_empty === (w2r_ptr === gray_rd_ptr));
    endproperty
    empty_equals_avail_as: assert property (empty_equals_avail)
        else $error("empty != w2r_ptr === gray_rd_ptr:  o_empty=%b", o_empty);
    cover property (empty_equals_avail);

    // property empty_equals_avail;
    //     @(posedge i_r_clk) disable iff (rst_off)
    //     (o_empty === ((avail == '0) || (avail > F_DEPTH)));
    // endproperty
    // empty_equals_avail_as: assert property (empty_equals_avail)
    //     else $error("empty != (avail < 4): avail=%0d o_empty=%b", avail, o_empty);
    // cover property (empty_equals_avail);


    cover property (@(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
                    (i_w_inc === 1'b1 && o_full === 1'b1));
    cover property (@(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
                    (i_r_inc === 1'b1 && o_empty === 1'b1));

endmodule

`endif // ASYNC_FIFO_MBRX_ASSERTIONS_SV


