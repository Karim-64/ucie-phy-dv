class async_fifo_sbrx_virtual_sequencer
    extends uvm_sequencer #(uvm_sequence_item);

    `uvm_component_utils(async_fifo_sbrx_virtual_sequencer)

    async_fifo_sbrx_write_sequencer wr_seqr;
    async_fifo_sbrx_read_sequencer  rd_seqr;

    function new(string name = "async_fifo_sbrx_virtual_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass