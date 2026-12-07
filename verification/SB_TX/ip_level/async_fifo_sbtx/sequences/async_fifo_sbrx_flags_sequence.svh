`ifndef ASYNC_FIFO_SBRX_FLAGS_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_FLAGS_SEQUENCE_SVH

class async_fifo_sbrx_flags_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_flags_sequence)

    function new(string name = "async_fifo_sbrx_flags_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        async_fifo_sbrx_sequence_item rd_item;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_sbrx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-04: FLAGS + SYNCHRONIZATION
        //======================================================

        `uvm_info("VPLAN", "Running VR-FLG-01", UVM_LOW)
        reset_both();
        repeat (CDC_WAIT) rd(0);
        wr(1, 64'h1111, 1, 3'b101); wr(0);
        repeat (CDC_WAIT) rd(0);
        wr(1, 64'h2222, 1, 3'b010); wr(0);
        repeat (CDC_WAIT) rd(0);
        rd(1); rd(1); rd(0);
        repeat (CDC_WAIT) wr(0);

        `uvm_info("VPLAN", "Running VR-FLG-02 (fill to F_DEPTH and drain)", UVM_LOW)
        reset_both();
        fill_random(F_DEPTH);
        wr(0);
        repeat (CDC_WAIT) rd(0);
        repeat (F_DEPTH) rd(1);
        rd(0);
        repeat (CDC_WAIT) wr(0);

        `uvm_info("VPLAN", "Running VR-FLG-03 (empty & full assertion/deassertion latency)", UVM_LOW)
        repeat (2) begin
            reset_both();
            wr(1, 64'h1111, 1, 3'b111); wr(0);
            repeat (CDC_WAIT) rd(0); // Observe empty deassertion latency
            rd(1); rd(0);
            repeat (CDC_WAIT) wr(0);
            fill_random(F_DEPTH);
            wr(0);
            repeat (CDC_WAIT) rd(0);
            rd(1); rd(0); // Free space from full
            repeat (CDC_WAIT) wr(0); // Observe full deassertion latency
            repeat (F_DEPTH - 1) rd(1);
            rd(0);
            repeat (CDC_WAIT) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-FLG-04", UVM_LOW)
        reset_both();
        repeat (160) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1;})
                `uvm_fatal("RAND", "VR-FLG-04 write")
            if (!rd_item.randomize() with {sys_rst == 1;})
                `uvm_fatal("RAND", "VR-FLG-04 read")
            fork
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in, 1,
                   {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
                rd(rd_item.async_fifo_rd_en);
            join
        end
        wr(0);
        repeat (CDC_WAIT) rd(0);
        repeat (F_DEPTH) rd(1);
        rd(0);
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_FLAGS_SEQUENCE_SVH
