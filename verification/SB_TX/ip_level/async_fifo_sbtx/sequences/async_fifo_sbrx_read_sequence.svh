`ifndef ASYNC_FIFO_SBRX_READ_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_READ_SEQUENCE_SVH

class async_fifo_sbrx_read_sequence extends
    uvm_sequence #(async_fifo_sbrx_sequence_item);

    `uvm_object_utils(async_fifo_sbrx_read_sequence)

    `uvm_declare_p_sequencer(async_fifo_sbrx_read_sequencer)

    // Configurable from the base/virtual sequence
    bit rst_n  = 1'b1;
    bit enable = 1'b0;

    function new(string name = "async_fifo_sbrx_read_sequence");
        super.new(name);
    endfunction


    task body();

        async_fifo_sbrx_sequence_item req;

        req = async_fifo_sbrx_sequence_item::type_id::create("req");

        start_item(req);

        req.sys_rst          = rst_n;
        req.async_fifo_rd_en = enable;

        finish_item(req);
        p_sequencer.seqr_aport.write(req);

    endtask

endclass

`endif