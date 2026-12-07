`ifndef ASYNC_FIFO_SBRX_FLOW_CONTROL_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_FLOW_CONTROL_SEQUENCE_SVH

class async_fifo_sbrx_flow_control_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_flow_control_sequence)

    function new(string name = "async_fifo_sbrx_flow_control_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        async_fifo_sbrx_sequence_item rd_item;
        int unsigned gap;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_sbrx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-06: FLOW CONTROL
        //======================================================

        `uvm_info("VPLAN", "Running VR-FC-01", UVM_LOW)
        repeat (2) begin
            reset_both();
            repeat (3) rd(1); // Empty, blocked reads
            rd(0);
            fill_random(F_DEPTH);
            repeat (4) begin
                if (!wr_item.randomize() with {sb_sys_rst == 1;})
                    `uvm_fatal("RAND", "VR-FC-01 blocked")
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in, 1,
                   {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            end
            wr(0);
            repeat (CDC_WAIT) rd(0);
            repeat (F_DEPTH) rd(1);
            rd(0);
        end

        `uvm_info("VPLAN", "Running VR-FC-02", UVM_LOW)
        reset_both();
        repeat (160) begin
            if (!wr_item.randomize() with {
                sb_sys_rst == 1;
                async_fifo_wr_en dist {0 := 40, 1 := 60};
            }) `uvm_fatal("RAND", "VR-FC-02 write")
            if (!rd_item.randomize() with {
                sys_rst == 1;
                async_fifo_rd_en dist {0 := 45, 1 := 55};
            }) `uvm_fatal("RAND", "VR-FC-02 read")
            fork
                wr(wr_item.async_fifo_wr_en, wr_item.async_fifo_data_in, 1,
                   {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
                rd(rd_item.async_fifo_rd_en);
            join
            gap = $urandom_range(0, 2);
            repeat (gap) begin
                fork wr(0); rd(0); join
            end
        end
        fork wr(0); rd(0); join
        repeat (CDC_WAIT) rd(0);
        repeat (F_DEPTH) rd(1);
        rd(0);
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_FLOW_CONTROL_SEQUENCE_SVH
