`ifndef ASYNC_FIFO_SBTX_ASSERTIONS_SV
`define ASYNC_FIFO_SBTX_ASSERTIONS_SV

// Pure black-box (pin-only) SystemVerilog Assertions for Async_fifo_SBTX
module async_fifo_sbtx_assertions #(
    parameter DATA_SIZE = 64
)(
    input logic                 i_w_clk,
    input logic                 i_w_rstn,
    input logic                 i_w_inc,
    input logic [DATA_SIZE-1:0] i_w_data,
    input logic                 i_Data_Marker,
    input logic                 i_D2D_PHY_Marker,
    input logic                 i_Comp_Marker,
    input logic                 o_full,

    input logic                 i_r_clk,
    input logic                 i_r_rstn,
    input logic                 i_r_inc,
    input logic [DATA_SIZE-1:0] o_r_data,
    input logic                 o_Data_Marker,
    input logic                 o_D2D_PHY_Marker,
    input logic                 o_Comp_Marker,
    input logic                 o_empty
);

    timeunit 1ns;
    timeprecision 1ps;

    // -------------------------------------------------------------------------
    // Reset assertions (pin-only)
    // -------------------------------------------------------------------------
    always_comb begin
        if ((i_w_rstn === 1'b0) && (i_r_rstn === 1'b0)) begin
            full_reset_as: assert final (o_full === 1'b0)
                else $error("[ASSERTION_ERROR] o_full not 0 during coordinated reset");

            empty_reset_as: assert final (o_empty === 1'b1)
                else $error("[ASSERTION_ERROR] o_empty not 1 during coordinated reset");
        end

        if (i_r_inc === 1'b0) begin
            idle_read_data_zero_as: assert final (o_r_data === '0)
                else $error("[ASSERTION_ERROR] o_r_data not 0 when i_r_inc==0");

            idle_read_markers_zero_as: assert final ({o_Data_Marker, o_D2D_PHY_Marker, o_Comp_Marker} === 3'b000)
                else $error("[ASSERTION_ERROR] o_*_Marker not 0 when i_r_inc==0");
        end
    end

    // -------------------------------------------------------------------------
    // Flag X/Z cleanliness after reset
    // -------------------------------------------------------------------------
    property full_known;
        @(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1)
        !$isunknown(o_full);
    endproperty
    full_known_as: assert property (full_known)
        else $error("[ASSERTION_ERROR] o_full is X/Z");

    property empty_known;
        @(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
        !$isunknown(o_empty);
    endproperty
    empty_known_as: assert property (empty_known)
        else $error("[ASSERTION_ERROR] o_empty is X/Z");

    // -------------------------------------------------------------------------
    // Accepted read outputs must be known (0-cycle combinational read)
    // -------------------------------------------------------------------------
    property read_data_known_on_valid_read;
        @(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1)
        (i_r_inc === 1'b1 && o_empty === 1'b0)
        |-> (!$isunknown(o_r_data) && !$isunknown({o_Data_Marker, o_D2D_PHY_Marker, o_Comp_Marker}));
    endproperty
    read_data_known_on_valid_read_as: assert property (read_data_known_on_valid_read)
        else $error("[ASSERTION_ERROR] X/Z on o_r_data or markers during accepted read");

    // -------------------------------------------------------------------------
    // Protocol cover properties (black-box)
    // -------------------------------------------------------------------------
    cover_accepted_write: cover property (@(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1) (i_w_inc && !o_full));
    cover_blocked_write:  cover property (@(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1) (i_w_inc && o_full));
    cover_full_rise:      cover property (@(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1) $rose(o_full));
    cover_full_fall:      cover property (@(posedge i_w_clk) disable iff (i_w_rstn !== 1'b1) $fell(o_full));

    cover_accepted_read:  cover property (@(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1) (i_r_inc && !o_empty));
    cover_blocked_read:   cover property (@(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1) (i_r_inc && o_empty));
    cover_empty_rise:     cover property (@(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1) $rose(o_empty));
    cover_empty_fall:     cover property (@(posedge i_r_clk) disable iff (i_r_rstn !== 1'b1) $fell(o_empty));

endmodule

`endif // ASYNC_FIFO_SBTX_ASSERTIONS_SV
