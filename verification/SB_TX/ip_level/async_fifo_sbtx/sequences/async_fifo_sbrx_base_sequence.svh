`ifndef ASYNC_FIFO_SBRX_BASE_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_BASE_SEQUENCE_SVH

class async_fifo_sbrx_base_sequence extends uvm_sequence #(uvm_sequence_item);

    `uvm_object_utils(async_fifo_sbrx_base_sequence)
    `uvm_declare_p_sequencer(async_fifo_sbrx_virtual_sequencer)

    localparam int CDC_WAIT = 6;

    function new(string name = "async_fifo_sbrx_base_sequence");
        super.new(name);
    endfunction

    // One write-domain cycle (optional 3-bit markers: {Data, D2D_PHY, Comp})
    task wr(input bit en,
            input bit [DATA_WIDTH-1:0] value = '0,
            input bit rst_n = 1,
            input bit [2:0] markers = 3'b000);
        async_fifo_sbrx_write_sequence s;
        s = async_fifo_sbrx_write_sequence::type_id::create("write_sequence");
        s.enable         = en;
        s.data           = value;
        s.rst_n          = rst_n;
        s.data_marker    = markers[2];
        s.d2d_phy_marker = markers[1];
        s.comp_marker    = markers[0];
        s.start(p_sequencer.wr_seqr);
    endtask

    // One read-domain cycle
    task rd(input bit en, input bit rst_n = 1);
        async_fifo_sbrx_read_sequence s;
        s = async_fifo_sbrx_read_sequence::type_id::create("read_sequence");
        s.enable = en;
        s.rst_n  = rst_n;
        s.start(p_sequencer.rd_seqr);
    endtask

    // Reset both domains
    task reset_both();
        fork
            begin
                repeat (4) wr(0, '0, 0);
                wr(0, '0, 1);
            end
            begin
                repeat (4) rd(0, 0);
                rd(0, 1);
            end
        join
    endtask

    // Fill FIFO with count randomized entries (data + 3 markers)
    task fill_random(input int unsigned count = F_DEPTH);
        async_fifo_sbrx_sequence_item item;
        item = async_fifo_sbrx_sequence_item::type_id::create("fill_item");
        repeat (count) begin
            if (!item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "fill_random failed")
            wr(1, item.async_fifo_data_in, 1,
               {item.i_Data_Marker, item.i_D2D_PHY_Marker, item.i_Comp_Marker});
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_BASE_SEQUENCE_SVH
