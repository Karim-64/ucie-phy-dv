`ifndef ASYNC_FIFO_SBRX_WRAP_AROUND_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_WRAP_AROUND_SEQUENCE_SVH

class async_fifo_sbrx_wrap_around_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_wrap_around_sequence)

    function new(string name = "async_fifo_sbrx_wrap_around_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");

        //======================================================
        // AF-07: POINTER WRAP-AROUND
        //======================================================

        `uvm_info("VPLAN", "Running VR-WRP-01 (wrap 7-bit pointers across 2*F_DEPTH=128 entries)", UVM_LOW)
        reset_both();
        // 4 rounds of 40 write/read pairs = 160 entries (> 128 wrap boundary)
        repeat (4) begin
            fill_random(40);
            wr(0);
            repeat (CDC_WAIT) rd(0);
            repeat (40) rd(1);
            rd(0);
            repeat (CDC_WAIT) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-WRP-02 (140 single write/read pairs across pointer wrap)", UVM_LOW)
        reset_both();
        repeat (140) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-WRP-02 alternating")
            wr(1, wr_item.async_fifo_data_in, 1,
               {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            wr(0);
            repeat (CDC_WAIT) rd(0);
            rd(1); rd(0);
            repeat (CDC_WAIT) wr(0);
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_WRAP_AROUND_SEQUENCE_SVH
