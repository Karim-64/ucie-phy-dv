`ifndef ASYNC_FIFO_MBRX_VIRTUAL_SEQUENCER_SVH
`define ASYNC_FIFO_MBRX_VIRTUAL_SEQUENCER_SVH

class async_fifo_mbrx_virtual_sequencer
    extends uvm_sequencer #(uvm_sequence_item);

    `uvm_component_utils(async_fifo_mbrx_virtual_sequencer)

    async_fifo_mbrx_write_sequencer wr_seqr;
    async_fifo_mbrx_read_sequencer  rd_seqr;

    // Read-only handle used by sequences that need the DUT flags.
    virtual async_fifo_mbrx_if #(W_D_SIZE, R_D_SIZE_Bytes) vif;

    function new(string name = "async_fifo_mbrx_virtual_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif // ASYNC_FIFO_MBRX_VIRTUAL_SEQUENCER_SVH
