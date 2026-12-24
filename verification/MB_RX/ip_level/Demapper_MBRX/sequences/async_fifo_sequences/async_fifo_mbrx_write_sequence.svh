`ifndef ASYNC_FIFO_MBRX_WRITE_SEQUENCE_SVH
`define ASYNC_FIFO_MBRX_WRITE_SEQUENCE_SVH

//=============================================================================
// One write-domain (i_w_clk) cycle.
//   wr_rst_n : active-low write reset value
//   enable   : i_w_inc
//   data     : i_w_data (128-bit word)
// A word is accepted by the DUT only when enable & !o_full.
//=============================================================================
class async_fifo_mbrx_write_sequence extends uvm_sequence #(async_fifo_mbrx_sequence_item);

    `uvm_object_utils(async_fifo_mbrx_write_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbrx_write_sequencer)

    bit                     wr_rst_n = 1'b1;
    bit                     enable   = 1'b0;
    async_fifo_mbrx_word_t  data     = '0;

    function new(string name = "async_fifo_mbrx_write_sequence");
        super.new(name);
    endfunction

    task body();

        async_fifo_mbrx_sequence_item req;

        req = async_fifo_mbrx_sequence_item::type_id::create("req");

        start_item(req);

        req.i_w_rstn = wr_rst_n;
        req.i_w_inc  = enable;
        req.i_w_data = data;

        finish_item(req);

        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif // ASYNC_FIFO_MBRX_WRITE_SEQUENCE_SVH
