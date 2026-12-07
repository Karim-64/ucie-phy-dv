`ifndef ASYNC_FIFO_SBRX_OVF_UDF_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_OVF_UDF_SEQUENCE_SVH

class async_fifo_sbrx_ovf_udf_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_ovf_udf_sequence)

    function new(string name = "async_fifo_sbrx_ovf_udf_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        async_fifo_sbrx_sequence_item rd_item;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_sbrx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-08: OVERFLOW / UNDERFLOW
        //======================================================

        `uvm_info("VPLAN", "Running VR-OVF-01 (fill to F_DEPTH then attempt overflow & post-drain underflow)", UVM_LOW)
        repeat (2) begin
            reset_both();
            fill_random(F_DEPTH);
            repeat (4) begin
                if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                    `uvm_fatal("RAND", "VR-OVF-01 blocked write")
                wr(1, wr_item.async_fifo_data_in, 1,
                   {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            end
            wr(0);
            repeat (CDC_WAIT) rd(0);
            repeat (F_DEPTH) rd(1);
            repeat (5) rd(1); // Post-drain empty attempts
            rd(0);
        end

        `uvm_info("VPLAN", "Running VR-OVF-02 (underflow on empty, full burst overflow, randomized traffic)", UVM_LOW)
        reset_both();
        repeat (10) rd(1); // Initial underflow attempts
        rd(0);
        fill_random(F_DEPTH);
        repeat (10) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-OVF-02 blocked write")
            wr(1, wr_item.async_fifo_data_in, 1,
               {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
        end
        wr(0);
        repeat (CDC_WAIT) rd(0);
        repeat (F_DEPTH) rd(1);
        repeat (10) rd(1);
        rd(0);
        repeat (200) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1;})
                `uvm_fatal("RAND", "VR-OVF-02 write")
            if (!rd_item.randomize() with {sys_rst == 1;})
                `uvm_fatal("RAND", "VR-OVF-02 read")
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
`endif // ASYNC_FIFO_SBRX_OVF_UDF_SEQUENCE_SVH
