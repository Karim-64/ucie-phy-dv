
`ifndef ASYNC_FIFO_SBRX_WRITE_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_WRITE_SEQUENCE_SVH

class async_fifo_sbrx_write_sequence extends uvm_sequence #(async_fifo_sbrx_sequence_item);

    `uvm_object_utils(async_fifo_sbrx_write_sequence)
    `uvm_declare_p_sequencer(async_fifo_sbrx_write_sequencer)

    bit rst_n = 1;
    bit enable = 0;
    bit [DATA_WIDTH-1:0] data = '0;
    bit data_marker = 0;
    bit d2d_phy_marker = 0;
    bit comp_marker = 0;

    function new(string name = "async_fifo_sbrx_write_sequence");
        super.new(name);
    endfunction

    task body();

        async_fifo_sbrx_sequence_item req;

        req = async_fifo_sbrx_sequence_item::type_id::create("req");

        start_item(req);

        req.sb_sys_rst         = rst_n;
        req.async_fifo_wr_en   = enable;
        req.async_fifo_data_in = data;
        req.i_Data_Marker      = data_marker;
        req.i_D2D_PHY_Marker   = d2d_phy_marker;
        req.i_Comp_Marker      = comp_marker;

        finish_item(req);

        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif
