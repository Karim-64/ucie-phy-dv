`ifndef ASYNC_FIFO_MBTX_ASSERTIONS_SV
`define ASYNC_FIFO_MBTX_ASSERTIONS_SV
// Bind to the MB_TX Async_FIFO (module Async_FIFO). Same style as the SBRX one.
// Write domain = lclk / lclk_RST, read domain = MB_CLK / rst_n.
// Internal signals are connected by bind (names from rx_Async_FIFO_MBTX.sv):
//   wr_ptr<-wr_ptr_bin, wr_ptr_gray, rd_ptr<-rd_ptr_bin, rd_ptr_gray,
//   wr_gray_sync1/2<-wr_ptr_gray_sync1/2, rd_gray_sync1/2<-rd_ptr_gray_sync1/2,
//   mem0..3<-FIFO_Mem[0..3]
module async_fifo_mbtx_assertions #(
    parameter DATA_BITS = 512
)(
    input logic                 lclk,
    input logic                 MB_CLK,
    input logic                 lclk_RST,
    input logic                 rst_n,
    input logic                 lp_valid,
    input logic                 lp_irdy,
    input logic                 wr_en,
    input logic [DATA_BITS-1:0] lp_data,
    input logic                 RD_EN,
    input logic [DATA_BITS-1:0] lp_data_Synch,
    input logic                 FULL,
    input logic                 EMPTY,
    input logic [2:0]           wr_ptr,
    input logic [2:0]           wr_ptr_gray,
    input logic [2:0]           rd_ptr,
    input logic [2:0]           rd_ptr_gray,
    input logic [2:0]           wr_gray_sync1,
    input logic [2:0]           wr_gray_sync2,
    input logic [2:0]           rd_gray_sync1,
    input logic [2:0]           rd_gray_sync2,
    input logic [DATA_BITS-1:0] mem0,
    input logic [DATA_BITS-1:0] mem1,
    input logic [DATA_BITS-1:0] mem2,
    input logic [DATA_BITS-1:0] mem3
);

    timeunit 1ns;
    timeprecision 1ps;

    wire wr_acc = (lp_valid === 1'b1 && lp_irdy === 1'b1 && wr_en === 1'b1 && FULL === 1'b0);
    wire wr_blk = !(lp_valid === 1'b1 && lp_irdy === 1'b1 && wr_en === 1'b1) || FULL === 1'b1;
    wire rd_acc = (RD_EN === 1'b1 && EMPTY === 1'b0);
    wire rd_blk = (RD_EN !== 1'b1 || EMPTY === 1'b1);

    //----------------------------------------------------------------------
    // Reset values (asynchronous resets, checked while the reset is low)
    //----------------------------------------------------------------------
    always_comb begin
        if (lclk_RST === 1'b0) begin
            wr_ptr_reset_as: assert final (wr_ptr === 3'b000 && wr_ptr_gray === 3'b000)
                else $error("[ASSERTION_ERROR] write pointers reset failed");
            rd_sync1_reset_as: assert final (rd_gray_sync1 === 3'b000)
                else $error("[ASSERTION_ERROR] rd_gray_sync1 reset failed");
            rd_sync2_reset_as: assert final (rd_gray_sync2 === 3'b000)
                else $error("[ASSERTION_ERROR] rd_gray_sync2 reset failed");
            mem_reset_as: assert final (mem0 === '0 && mem1 === '0 && mem2 === '0 && mem3 === '0)
                else $error("[ASSERTION_ERROR] memory clear on lclk_RST failed");
        end

        if (rst_n === 1'b0) begin
            rd_ptr_reset_as: assert final (rd_ptr === 3'b000 && rd_ptr_gray === 3'b000)
                else $error("[ASSERTION_ERROR] read pointers reset failed");
            wr_sync1_reset_as: assert final (wr_gray_sync1 === 3'b000)
                else $error("[ASSERTION_ERROR] wr_gray_sync1 reset failed");
            wr_sync2_reset_as: assert final (wr_gray_sync2 === 3'b000)
                else $error("[ASSERTION_ERROR] wr_gray_sync2 reset failed");
            data_out_reset_as: assert final (lp_data_Synch === '0)
                else $error("[ASSERTION_ERROR] lp_data_Synch reset failed");
        end

        if (lclk_RST === 1'b0 && rst_n === 1'b0) begin
            full_reset_as: assert final (FULL === 1'b0)
                else $error("[ASSERTION_ERROR] FULL after reset failed");
            empty_reset_as: assert final (EMPTY === 1'b1)
                else $error("[ASSERTION_ERROR] EMPTY after reset failed");
        end
    end

    //----------------------------------------------------------------------
    // Write side
    //----------------------------------------------------------------------
    property write_pointer_increment;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        wr_acc |=> (wr_ptr === (($past(wr_ptr) + 3'd1) & 3'b111));
    endproperty
    write_pointer_increment_as: assert property(write_pointer_increment)
        else $error("[ASSERTION_ERROR] write_pointer_increment failed");
    cover property(write_pointer_increment);

    property write_pointer_hold;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        wr_blk |=> $stable(wr_ptr);
    endproperty
    write_pointer_hold_as: assert property(write_pointer_hold)
        else $error("[ASSERTION_ERROR] write_pointer_hold failed (lp_valid/lp_irdy/wr_en/FULL gating)");
    cover property(write_pointer_hold);

    property write_memory_hold;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        wr_blk |=> ($stable(mem0) && $stable(mem1) && $stable(mem2) && $stable(mem3));
    endproperty
    write_memory_hold_as: assert property(write_memory_hold)
        else $error("[ASSERTION_ERROR] write_memory_hold failed");
    cover property(write_memory_hold);

    // Accepted write stores lp_data in the addressed location
    property write_data_stored;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        wr_acc |=> ( ($past(wr_ptr[1:0]) == 2'd0 && mem0 === $past(lp_data)) ||
                     ($past(wr_ptr[1:0]) == 2'd1 && mem1 === $past(lp_data)) ||
                     ($past(wr_ptr[1:0]) == 2'd2 && mem2 === $past(lp_data)) ||
                     ($past(wr_ptr[1:0]) == 2'd3 && mem3 === $past(lp_data)) );
    endproperty
    write_data_stored_as: assert property(write_data_stored)
        else $error("[ASSERTION_ERROR] write_data_stored failed");
    cover property(write_data_stored);

    property write_pointer_wrap;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        (wr_ptr === 3'b111 && wr_acc) |=> (wr_ptr === 3'b000);
    endproperty
    write_pointer_wrap_as: assert property(write_pointer_wrap)
        else $error("[ASSERTION_ERROR] write_pointer_wrap failed");
    cover property(write_pointer_wrap);

    // Gray code consistent with the binary pointer
    property wr_gray_matches_bin;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        wr_ptr_gray === (wr_ptr ^ (wr_ptr >> 1));
    endproperty
    wr_gray_matches_bin_as: assert property(wr_gray_matches_bin)
        else $error("[ASSERTION_ERROR] wr_ptr_gray != bin2gray(wr_ptr)");
    cover property(wr_gray_matches_bin);

    // Gray pointer changes by one bit at most
    property wr_gray_one_bit;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        $countones(wr_ptr_gray ^ $past(wr_ptr_gray)) <= 1;
    endproperty
    wr_gray_one_bit_as: assert property(wr_gray_one_bit)
        else $error("[ASSERTION_ERROR] wr_ptr_gray changed by more than one bit");
    cover property(wr_gray_one_bit);

    //----------------------------------------------------------------------
    // Read side
    //----------------------------------------------------------------------
    property read_pointer_increment;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        rd_acc |=> (rd_ptr === (($past(rd_ptr) + 3'd1) & 3'b111));
    endproperty
    read_pointer_increment_as: assert property(read_pointer_increment)
        else $error("[ASSERTION_ERROR] read_pointer_increment failed");
    cover property(read_pointer_increment);

    property read_pointer_hold;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        rd_blk |=> $stable(rd_ptr);
    endproperty
    read_pointer_hold_as: assert property(read_pointer_hold)
        else $error("[ASSERTION_ERROR] read_pointer_hold failed");
    cover property(read_pointer_hold);

    // Registered output holds unless a read was accepted (F5, F6)
    property read_data_hold;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        rd_blk |=> $stable(lp_data_Synch);
    endproperty
    read_data_hold_as: assert property(read_data_hold)
        else $error("[ASSERTION_ERROR] read_data_hold failed");
    cover property(read_data_hold);

    // 1-cycle read latency: accepted read -> output = addressed location
    property read_data_from_memory;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        rd_acc |=> ( ($past(rd_ptr[1:0]) == 2'd0 && lp_data_Synch === $past(mem0)) ||
                     ($past(rd_ptr[1:0]) == 2'd1 && lp_data_Synch === $past(mem1)) ||
                     ($past(rd_ptr[1:0]) == 2'd2 && lp_data_Synch === $past(mem2)) ||
                     ($past(rd_ptr[1:0]) == 2'd3 && lp_data_Synch === $past(mem3)) );
    endproperty
    read_data_from_memory_as: assert property(read_data_from_memory)
        else $error("[ASSERTION_ERROR] read_data_from_memory failed");
    cover property(read_data_from_memory);

    property read_pointer_wrap;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        (rd_ptr === 3'b111 && rd_acc) |=> (rd_ptr === 3'b000);
    endproperty
    read_pointer_wrap_as: assert property(read_pointer_wrap)
        else $error("[ASSERTION_ERROR] read_pointer_wrap failed");
    cover property(read_pointer_wrap);

    property rd_gray_matches_bin;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        rd_ptr_gray === (rd_ptr ^ (rd_ptr >> 1));
    endproperty
    rd_gray_matches_bin_as: assert property(rd_gray_matches_bin)
        else $error("[ASSERTION_ERROR] rd_ptr_gray != bin2gray(rd_ptr)");
    cover property(rd_gray_matches_bin);

    property rd_gray_one_bit;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        $countones(rd_ptr_gray ^ $past(rd_ptr_gray)) <= 1;
    endproperty
    rd_gray_one_bit_as: assert property(rd_gray_one_bit)
        else $error("[ASSERTION_ERROR] rd_ptr_gray changed by more than one bit");
    cover property(rd_gray_one_bit);

    //----------------------------------------------------------------------
    // Synchronizers (2 flops each)
    //----------------------------------------------------------------------
    property write_sync_stage1;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        ##1 (wr_gray_sync1 === $past(wr_ptr_gray));
    endproperty
    write_sync_stage1_as: assert property(write_sync_stage1)
        else $error("[ASSERTION_ERROR] write_sync_stage1 failed");
    cover property(write_sync_stage1);

    property write_sync_stage2;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        ##1 (wr_gray_sync2 === $past(wr_gray_sync1));
    endproperty
    write_sync_stage2_as: assert property(write_sync_stage2)
        else $error("[ASSERTION_ERROR] write_sync_stage2 failed");
    cover property(write_sync_stage2);

    property read_sync_stage1;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        ##1 (rd_gray_sync1 === $past(rd_ptr_gray));
    endproperty
    read_sync_stage1_as: assert property(read_sync_stage1)
        else $error("[ASSERTION_ERROR] read_sync_stage1 failed");
    cover property(read_sync_stage1);

    property read_sync_stage2;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        ##1 (rd_gray_sync2 === $past(rd_gray_sync1));
    endproperty
    read_sync_stage2_as: assert property(read_sync_stage2)
        else $error("[ASSERTION_ERROR] read_sync_stage2 failed");
    cover property(read_sync_stage2);

    //----------------------------------------------------------------------
    // Flags (gray-pointer comparison, pessimistic through the synchronizers)
    //----------------------------------------------------------------------
    property full_flag_correct;
        @(posedge lclk) disable iff (lclk_RST !== 1'b1)
        (FULL === ((wr_ptr_gray[2] != rd_gray_sync2[2]) &&
                   (wr_ptr_gray[1] != rd_gray_sync2[1]) &&
                   (wr_ptr_gray[0] == rd_gray_sync2[0])));
    endproperty
    full_flag_correct_as: assert property(full_flag_correct)
        else $error("[ASSERTION_ERROR] full_flag_correct failed");
    cover property(full_flag_correct);

    property empty_flag_correct;
        @(posedge MB_CLK) disable iff (rst_n !== 1'b1)
        (EMPTY === (rd_ptr_gray == wr_gray_sync2));
    endproperty
    empty_flag_correct_as: assert property(empty_flag_correct)
        else $error("[ASSERTION_ERROR] empty_flag_correct failed");
    cover property(empty_flag_correct);

    // Occupancy never exceeds depth (true pointer difference, 4 entries)
    // property occupancy_bound;
    //     @(posedge lclk) disable iff (lclk_RST !== 1'b1 || rst_n !== 1'b1)
    //     ((wr_ptr - rd_ptr) & 3'b111) <= 3'd4;
    // endproperty
    // occupancy_bound_as: assert property(occupancy_bound)
    //     else $error("[ASSERTION_ERROR] occupancy exceeds FIFO depth (overflow/underflow)");
    // cover property(occupancy_bound);

endmodule

`endif // ASYNC_FIFO_MBTX_ASSERTIONS_SV