`ifndef ASYNC_FIFO_MBTX_WRITE_SEQUENCE_SVH
`define ASYNC_FIFO_MBTX_WRITE_SEQUENCE_SVH

//=============================================================================
// One write-domain (lclk) cycle.
//   wr_rst_n : active-low write reset value
//   valid    : lp_valid
//   irdy     : lp_irdy
//   enable   : wr_en
// A word is accepted by the DUT only when valid & irdy & enable & !FULL.
//=============================================================================
class async_fifo_mbtx_write_sequence extends uvm_sequence #(async_fifo_mbtx_sequence_item);

    `uvm_object_utils(async_fifo_mbtx_write_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbtx_write_sequencer)

    bit                     wr_rst_n = 1'b1;
    bit                     valid    = 1'b1;
    bit                     irdy     = 1'b1;
    bit                     enable   = 1'b0;
    async_fifo_mbtx_word_t  data     = '0;

    function new(string name = "async_fifo_mbtx_write_sequence");
        super.new(name);
    endfunction

    task body();

        async_fifo_mbtx_sequence_item req;

        req = async_fifo_mbtx_sequence_item::type_id::create("req");

        start_item(req);

        req.lclk_RST = wr_rst_n;
        req.lp_valid = valid;
        req.lp_irdy  = irdy;
        req.wr_en    = enable;
        req.lp_data  = data;

        finish_item(req);

        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif // ASYNC_FIFO_MBTX_WRITE_SEQUENCE_SVH
