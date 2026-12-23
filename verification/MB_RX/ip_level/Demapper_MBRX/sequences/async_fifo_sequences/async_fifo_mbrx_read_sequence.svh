`ifndef ASYNC_FIFO_MBRX_READ_SEQUENCE_SVH
`define ASYNC_FIFO_MBRX_READ_SEQUENCE_SVH

//=============================================================================
// One read-domain (i_r_clk) cycle.
//   rst_n  : active-low read reset value
//   enable : i_r_inc
// A pop is accepted by the DUT only when enable & !o_empty. Each accepted
// pop removes one whole 4-word (64-byte) chunk.
//=============================================================================
class async_fifo_mbrx_read_sequence extends
    uvm_sequence #(async_fifo_mbrx_sequence_item);

    `uvm_object_utils(async_fifo_mbrx_read_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbrx_read_sequencer)

    bit rst_n  = 1'b1;
    bit enable = 1'b0;

    function new(string name = "async_fifo_mbrx_read_sequence");
        super.new(name);
    endfunction

    task body();

        async_fifo_mbrx_sequence_item req;

        req = async_fifo_mbrx_sequence_item::type_id::create("req");

        start_item(req);

        req.i_r_rstn = rst_n;
        req.i_r_inc  = enable;

        finish_item(req);

        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif // ASYNC_FIFO_MBRX_READ_SEQUENCE_SVH
