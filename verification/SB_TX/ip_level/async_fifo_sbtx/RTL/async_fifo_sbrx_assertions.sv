`ifndef ASYNC_FIFO_SBRX_ASSERTIONS_APB_STYLE_SV
`define ASYNC_FIFO_SBRX_ASSERTIONS_APB_STYLE_SV
module async_fifo_sbrx_assertions #(
    parameter DATA_WIDTH = 64
)(
    input logic                  sb_clk,
    input logic                  lclk,
    input logic                  sb_sys_rst,
    input logic                  sys_rst,
    input logic                  async_fifo_wr_en,
    input logic [DATA_WIDTH-1:0] async_fifo_data_in,
    input logic                  async_fifo_rd_en,
    input logic [DATA_WIDTH-1:0] async_fifo_data_out,
    input logic                  async_fifo_full,
    input logic                  async_fifo_empty,
    input logic [1:0]            wr_ptr,
    input logic [1:0]            rd_ptr,
    input logic [1:0]            wr_ptr_sync_ff1,
    input logic [1:0]            wr_ptr_sync,
    input logic [1:0]            rd_ptr_sync_ff1,
    input logic [1:0]            rd_ptr_sync,
    input logic [DATA_WIDTH-1:0] mem0,
    input logic [DATA_WIDTH-1:0] mem1
);

    timeunit 1ns;
    timeprecision 1ps;



    always_comb begin
        if (sb_sys_rst === 1'b0) begin
            wr_ptr_reset_as: assert final (wr_ptr === 2'b00)
                else $error("[ASSERTION_ERROR] wr_ptr_reset failed");

            rd_sync_ff1_reset_as: assert final (rd_ptr_sync_ff1 === 2'b00)
                else $error("[ASSERTION_ERROR] rd_sync_ff1_reset failed");

            rd_sync_ff2_reset_as: assert final (rd_ptr_sync === 2'b00)
                else $error("[ASSERTION_ERROR] rd_sync_ff2_reset failed");
        end

        if (sys_rst === 1'b0) begin
            rd_ptr_reset_as: assert final (rd_ptr === 2'b00)
                else $error("[ASSERTION_ERROR] rd_ptr_reset failed");

            wr_sync_ff1_reset_as: assert final (wr_ptr_sync_ff1 === 2'b00)
                else $error("[ASSERTION_ERROR] wr_sync_ff1_reset failed");

            wr_sync_ff2_reset_as: assert final (wr_ptr_sync === 2'b00)
                else $error("[ASSERTION_ERROR] wr_sync_ff2_reset failed");

            data_out_reset_as: assert final (async_fifo_data_out === '0)
                else $error("[ASSERTION_ERROR] data_out_reset failed");
        end

        if ((sb_sys_rst === 1'b0) && (sys_rst === 1'b0)) begin
            full_reset_as: assert final (async_fifo_full === 1'b0)
                else $error("[ASSERTION_ERROR] full_reset failed");

            empty_reset_as: assert final (async_fifo_empty === 1'b1)
                else $error("[ASSERTION_ERROR] empty_reset failed");
        end
    end


    // Accepted write: pointer increments modulo four after this edge's NBA.
    property write_pointer_increment;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        (async_fifo_wr_en === 1'b1 && async_fifo_full === 1'b0)
        |=> (wr_ptr === ($past(wr_ptr) + 2'd1));
    endproperty
    write_pointer_increment_as: assert property(write_pointer_increment)
        else $error("[ASSERTION_ERROR] write_pointer_increment failed");
    cover property(write_pointer_increment);

    // Disabled or full: write pointer must not advance.
    property write_pointer_hold;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        (async_fifo_wr_en === 1'b0 || async_fifo_full === 1'b1)
        |=> $stable(wr_ptr);
    endproperty
    write_pointer_hold_as: assert property(write_pointer_hold)
        else $error("[ASSERTION_ERROR] write_pointer_hold failed");
    cover property(write_pointer_hold);

   
    property write_memory_hold;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        (async_fifo_wr_en === 1'b0 || async_fifo_full === 1'b1)
        |=> ($stable(mem0) && $stable(mem1));
    endproperty
    write_memory_hold_as: assert property(write_memory_hold)
        else $error("[ASSERTION_ERROR] write_memory_hold failed");
    cover property(write_memory_hold);

    property read_pointer_increment;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        (async_fifo_rd_en === 1'b1 && async_fifo_empty === 1'b0)
        |=> (rd_ptr === ($past(rd_ptr) + 2'd1));
    endproperty
    read_pointer_increment_as: assert property(read_pointer_increment)
        else $error("[ASSERTION_ERROR] read_pointer_increment failed");
    cover property(read_pointer_increment);

    property read_pointer_hold;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        (async_fifo_rd_en === 1'b0 || async_fifo_empty === 1'b1)
        |=> $stable(rd_ptr);
    endproperty
    read_pointer_hold_as: assert property(read_pointer_hold)
        else $error("[ASSERTION_ERROR] read_pointer_hold failed");
    cover property(read_pointer_hold);

  
    property read_data_hold;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        (async_fifo_rd_en === 1'b0 || async_fifo_empty === 1'b1)
        |=> $stable(async_fifo_data_out);
    endproperty
    read_data_hold_as: assert property(read_data_hold)
        else $error("[ASSERTION_ERROR] read_data_hold failed");
    cover property(read_data_hold);


    property write_sync_stage1;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        1'b1 |=> (wr_ptr_sync_ff1 === $past(wr_ptr));
    endproperty
    write_sync_stage1_as: assert property(write_sync_stage1)
        else $error("[ASSERTION_ERROR] write_sync_stage1 failed");
    cover property(write_sync_stage1);

    property write_sync_stage2;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        1'b1 |=> (wr_ptr_sync === $past(wr_ptr_sync_ff1));
    endproperty
    write_sync_stage2_as: assert property(write_sync_stage2)
        else $error("[ASSERTION_ERROR] write_sync_stage2 failed");
    cover property(write_sync_stage2);

    property read_sync_stage1;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        1'b1 |=> (rd_ptr_sync_ff1 === $past(rd_ptr));
    endproperty
    read_sync_stage1_as: assert property(read_sync_stage1)
        else $error("[ASSERTION_ERROR] read_sync_stage1 failed");
    cover property(read_sync_stage1);

    property read_sync_stage2;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        1'b1 |=> (rd_ptr_sync === $past(rd_ptr_sync_ff1));
    endproperty
    read_sync_stage2_as: assert property(read_sync_stage2)
        else $error("[ASSERTION_ERROR] read_sync_stage2 failed");
    cover property(read_sync_stage2);


    property full_flag_correct;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        (async_fifo_full ===
            ((wr_ptr[1] != rd_ptr_sync[1]) &&
             (wr_ptr[0] == rd_ptr_sync[0])));
    endproperty
    full_flag_correct_as: assert property(full_flag_correct)
        else $error("[ASSERTION_ERROR] full_flag_correct failed");
    cover property(full_flag_correct);

    property empty_flag_correct;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        (async_fifo_empty === (wr_ptr_sync == rd_ptr));
    endproperty
    empty_flag_correct_as: assert property(empty_flag_correct)
        else $error("[ASSERTION_ERROR] empty_flag_correct failed");
    cover property(empty_flag_correct);

   
    property write_pointer_wrap;
        @(posedge sb_clk)
        disable iff (sb_sys_rst !== 1'b1)
        (wr_ptr === 2'b11 && async_fifo_wr_en === 1'b1 &&
                             async_fifo_full === 1'b0)
        |=> (wr_ptr === 2'b00);
    endproperty
    write_pointer_wrap_as: assert property(write_pointer_wrap)
        else $error("[ASSERTION_ERROR] write_pointer_wrap failed");
    cover property(write_pointer_wrap);

    property read_pointer_wrap;
        @(posedge lclk)
        disable iff (sys_rst !== 1'b1)
        (rd_ptr === 2'b11 && async_fifo_rd_en === 1'b1 &&
                             async_fifo_empty === 1'b0)
        |=> (rd_ptr === 2'b00);
    endproperty
    read_pointer_wrap_as: assert property(read_pointer_wrap)
        else $error("[ASSERTION_ERROR] read_pointer_wrap failed");
    cover property(read_pointer_wrap);

    
endmodule

`endif // ASYNC_FIFO_SBRX_ASSERTIONS_APB_STYLE_SV
