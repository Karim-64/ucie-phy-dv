`ifndef ASYNC_FIFO_MBTX_READ_SEQUENCE_SVH
`define ASYNC_FIFO_MBTX_READ_SEQUENCE_SVH

//=============================================================================
// One read-domain (MB_CLK) cycle.
//   rst_n  : active-low read reset value
//   enable : RD_EN
// A word is accepted by the DUT only when RD_EN & !EMPTY.
//=============================================================================
class async_fifo_mbtx_read_sequence extends
    uvm_sequence #(async_fifo_mbtx_sequence_item);

    `uvm_object_utils(async_fifo_mbtx_read_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbtx_read_sequencer)

    bit rst_n  = 1'b1;
    bit enable = 1'b0;

    function new(string name = "async_fifo_mbtx_read_sequence");
        super.new(name);
    endfunction

    task body();

        async_fifo_mbtx_sequence_item req;

        req = async_fifo_mbtx_sequence_item::type_id::create("req");

        start_item(req);

        req.rst_n = rst_n;
        req.RD_EN = enable;

        finish_item(req);

        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif // ASYNC_FIFO_MBTX_READ_SEQUENCE_SVH
