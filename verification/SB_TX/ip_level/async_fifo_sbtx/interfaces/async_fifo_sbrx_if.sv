
interface async_fifo_sbrx_if #(
    parameter DATA_WIDTH = 64
)(
    input logic sb_clk,
    input logic lclk
);

    // Write domain signals
    logic sb_sys_rst;
    logic async_fifo_wr_en;
    logic [DATA_WIDTH-1:0] async_fifo_data_in;
    logic i_Data_Marker;
    logic i_D2D_PHY_Marker;
    logic i_Comp_Marker;
    logic async_fifo_full;

    // Read domain signals
    logic sys_rst;
    logic async_fifo_rd_en;
    logic [DATA_WIDTH-1:0] async_fifo_data_out;
    logic o_Data_Marker;
    logic o_D2D_PHY_Marker;
    logic o_Comp_Marker;
    logic async_fifo_empty;

    //========================================
    // WRITE DRIVER CLOCKING BLOCK
    //========================================
    clocking wr_drv_cb @(negedge sb_clk);
        default input #1step output #0;

        output sb_sys_rst;
        output async_fifo_wr_en;
        output async_fifo_data_in;
        output i_Data_Marker;
        output i_D2D_PHY_Marker;
        output i_Comp_Marker;
    endclocking

    //========================================
    // WRITE MONITOR CLOCKING BLOCK
    //========================================
    clocking wr_mon_cb @(posedge sb_clk);
        default input #1step;

        input sb_sys_rst;
        input async_fifo_wr_en;
        input async_fifo_data_in;
        input i_Data_Marker;
        input i_D2D_PHY_Marker;
        input i_Comp_Marker;
        input async_fifo_full;
    endclocking

    //========================================
    // READ DRIVER CLOCKING BLOCK
    //========================================
    clocking rd_drv_cb @(negedge lclk);
        default input #1step output #0;

        output sys_rst;
        output async_fifo_rd_en;
    endclocking

    //========================================
    // READ MONITOR CLOCKING BLOCK
    //========================================
    clocking rd_mon_cb @(posedge lclk);
        default input #1step;

        input sys_rst;
        input async_fifo_rd_en;
        input async_fifo_empty;
        input async_fifo_data_out;
        input o_Data_Marker;
        input o_D2D_PHY_Marker;
        input o_Comp_Marker;
    endclocking

endinterface
