`ifndef ASYNC_FIFO_SBRX_SIGNOFF_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_SIGNOFF_SEQUENCE_SVH

class async_fifo_sbrx_signoff_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_signoff_sequence)

    function new(string name = "async_fifo_sbrx_signoff_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        async_fifo_sbrx_sequence_item rd_item;
        bit [DATA_WIDTH-1:0] value;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_sbrx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-09: REGRESSION / SIGN-OFF
        //======================================================

        `uvm_info("VPLAN", "Running VR-SIG-02", UVM_LOW)
        reset_both();
        for (int i = 0; i < 64; i++) begin
            // Walking one: only bit i is 1
            value = 64'h1 << i;
            wr(1, value);
            wr(0);
            repeat (4) rd(0);
            rd(1);
            rd(0);
            repeat (4) wr(0);
            // Walking zero: only bit i is 0
            value = ~(64'h1 << i);
            wr(1, value);
            wr(0);
            repeat (4) rd(0);
            rd(1);
            rd(0);
            repeat (4) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-SIG-03", UVM_LOW)
        reset_both();
        repeat (100) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1;})
                `uvm_fatal("RAND", "VR-SIG-03 write")
            if (!rd_item.randomize() with {sys_rst == 1;})
                `uvm_fatal("RAND", "VR-SIG-03 read")
            fork
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in);
                rd(rd_item.async_fifo_rd_en);
            join
        end
        wr(0);
        repeat (4) rd(0);
        repeat (2) rd(1);
        rd(0);

        `uvm_info("VPLAN", "Running VR-SIG-04", UVM_LOW)
        reset_both();
        // >=1000 randomized write/read operation windows
        repeat (1000) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1;})
                `uvm_fatal("RAND", "VR-SIG-04 write")
            if (!rd_item.randomize() with {sys_rst == 1;})
                `uvm_fatal("RAND", "VR-SIG-04 read")
            fork
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in);
                rd(rd_item.async_fifo_rd_en);
            join
        end
        wr(0);
        repeat (4) rd(0);
        repeat (2) rd(1);
        rd(0);
        // 20 two-write / two-read burst repetitions
        repeat (20) begin
            reset_both();
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-SIG-04 burst")
            wr(1, wr_item.async_fifo_data_in);
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-SIG-04 burst")
            wr(1, wr_item.async_fifo_data_in);
            wr(0);
            repeat (4) rd(0);
            rd(1); rd(1); rd(0);
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_SIGNOFF_SEQUENCE_SVH
