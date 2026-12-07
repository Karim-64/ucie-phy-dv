`ifndef ASYNC_FIFO_SBRX_WRITE_IFACE_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_WRITE_IFACE_SEQUENCE_SVH

class async_fifo_sbrx_write_iface_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_write_iface_sequence)

    function new(string name = "async_fifo_sbrx_write_iface_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        int unsigned hold_cycles;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");

        //======================================================
        // AF-02: WRITE INTERFACE
        //======================================================

        `uvm_info("VPLAN", "Running VR-WR-01", UVM_LOW)
        reset_both();
        wr(1, 64'h1234_5678_9ABC_DEF0);
        wr(1, 64'h0FED_CBA9_8765_4321);
        wr(0);
        repeat (4) rd(0);
        rd(1); rd(1); rd(0);
        repeat (4) wr(0);

        `uvm_info("VPLAN", "Running VR-WR-02 (full backpressure + release)", UVM_LOW)
        reset_both();
        fill_random(F_DEPTH); wr(0);
        repeat (CDC_WAIT) rd(0);
        fork
            begin
                repeat (6) wr(1, 64'h3333, 1, 3'b101); // Attempts across full release
                wr(0);
            end
            begin
                rd(1); rd(0); // Free one entry
                repeat (CDC_WAIT) rd(0);
            end
        join
        repeat (CDC_WAIT) rd(0);
        repeat (F_DEPTH) rd(1);
        rd(0);
        repeat (CDC_WAIT) wr(0);

        `uvm_info("VPLAN", "Running VR-WR-03 (full idle + blocked writes)", UVM_LOW)
        repeat (2) begin
            reset_both();
            fill_random(F_DEPTH);
            wr(0); // full=1, wr_en=0
            wr(1, 64'hDEAD, 1, 3'b111); // full=1, wr_en=1 (blocked)
            repeat (6) begin
                if (!wr_item.randomize() with {
                    sb_sys_rst == 1;
                    async_fifo_wr_en dist {0 := 40, 1 := 60};
                }) `uvm_fatal("RAND", "VR-WR-03 backpressure")
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in, 1,
                   {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            end
            wr(0);
            repeat (CDC_WAIT) rd(0);
            repeat (F_DEPTH) rd(1);
            rd(0);
        end

        `uvm_info("VPLAN", "Running VR-WR-04", UVM_LOW)
        repeat (12) begin
            reset_both();
            hold_cycles = $urandom_range(1, 10);
            repeat (hold_cycles) begin
                if (!wr_item.randomize() with {
                    sb_sys_rst == 1;
                    async_fifo_wr_en dist {0 := 30, 1 := 70};
                }) `uvm_fatal("RAND", "VR-WR-04")
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in);
            end
            wr(0);
            repeat (4) rd(0);
            rd(1); rd(0); // Partial drain
            repeat (4) wr(0);
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-WR-04 refill")
            wr(1, wr_item.async_fifo_data_in);
            wr(1, ~wr_item.async_fifo_data_in); // Next request may be blocked when full.
            wr(0);
            repeat (4) rd(0);
            rd(1); rd(1); rd(0);
            repeat (4) wr(0);
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_WRITE_IFACE_SEQUENCE_SVH
