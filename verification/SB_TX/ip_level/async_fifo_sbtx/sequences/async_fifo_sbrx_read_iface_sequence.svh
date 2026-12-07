`ifndef ASYNC_FIFO_SBRX_READ_IFACE_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_READ_IFACE_SEQUENCE_SVH

class async_fifo_sbrx_read_iface_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_read_iface_sequence)

    function new(string name = "async_fifo_sbrx_read_iface_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        async_fifo_sbrx_sequence_item rd_item;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_sbrx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-03: READ INTERFACE
        //======================================================

        `uvm_info("VPLAN", "Running VR-RD-01", UVM_LOW)
        reset_both();
        wr(1, 64'hDEAD_BEEF_1122_3344);
        wr(0);
        repeat (4) rd(0);
        rd(1); rd(0);
        repeat (2) rd(0); // Hold previous data
        repeat (2) rd(0, 0); // Reset output to zero
        rd(0, 1);
        repeat (2) rd(0);

        `uvm_info("VPLAN", "Running VR-RD-02", UVM_LOW)
        reset_both();
        fork
            begin
                repeat (2) wr(0);
                wr(1, 64'hABCD_0123_4567_89EF);
                wr(0);
            end
            begin
                repeat (7) rd(1); // Blocked then first legal read
                rd(0);
            end
        join

        `uvm_info("VPLAN", "Running VR-RD-03", UVM_LOW)
        repeat (12) begin
            reset_both();
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-RD-03 write")
            wr(1, wr_item.async_fifo_data_in);
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-RD-03 write")
            wr(1, wr_item.async_fifo_data_in);
            wr(0);
            repeat (4) rd(0);
            repeat (6) rd(1); // Hold through empty
            rd(0);
            repeat (6) begin
                if (!wr_item.randomize() with {sb_sys_rst == 1;})
                    `uvm_fatal("RAND", "VR-RD-03 write")
                if (!rd_item.randomize() with {sys_rst == 1;})
                    `uvm_fatal("RAND", "VR-RD-03 read")
                fork
                    wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in);
                    rd(rd_item.async_fifo_rd_en);
                join
            end
            wr(0);
            repeat (4) rd(0);
            repeat (2) rd(1);
            rd(0);
        end

        `uvm_info("VPLAN", "Running VR-RD-04", UVM_LOW)
        repeat (12) begin
            reset_both();
            repeat (5) begin
                if (!rd_item.randomize() with {sys_rst == 1;})
                    `uvm_fatal("RAND", "VR-RD-04 empty")
                rd(rd_item.async_fifo_rd_en);
            end
            rd(0);
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-RD-04 fill")
            wr(1, wr_item.async_fifo_data_in);
            wr(0);
            repeat (4) rd(0);
            repeat (7) begin
                if (!rd_item.randomize() with {sys_rst == 1;})
                    `uvm_fatal("RAND", "VR-RD-04 random read")
                rd(rd_item.async_fifo_rd_en);
            end
            repeat (4) rd(1);
            rd(0);
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_READ_IFACE_SEQUENCE_SVH
