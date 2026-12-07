`ifndef ASYNC_FIFO_SBRX_DATA_INTEGRITY_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_DATA_INTEGRITY_SEQUENCE_SVH

class async_fifo_sbrx_data_integrity_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_data_integrity_sequence)

    function new(string name = "async_fifo_sbrx_data_integrity_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        int unsigned gap;
        bit [DATA_WIDTH-1:0] value;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");

        //======================================================
        // AF-05: 64-BIT DATA INTEGRITY
        //======================================================

        `uvm_info("VPLAN", "Running VR-DAT-01 (64-bit corner patterns + all 8 marker combos)", UVM_LOW)
        reset_both();
        for (int mk = 0; mk < 8; mk++) begin
            for (int i = 0; i < 6; i++) begin
                case (i)
                    0: value = '0;
                    1: value = '1;
                    2: value = 64'h8000_0000_0000_0000;
                    3: value = 64'h0000_0000_0000_0001;
                    4: value = 64'h7FFF_FFFF_FFFF_FFFF;
                    5: value = 64'hFFFF_FFFF_FFFF_FFFE;
                endcase

                wr(1, value, 1, mk[2:0]);
                wr(0);
                repeat (CDC_WAIT) rd(0);
                rd(1); rd(0);
                repeat (CDC_WAIT) wr(0);
            end
        end

        `uvm_info("VPLAN", "Running VR-DAT-02", UVM_LOW)
        reset_both();
        repeat (12) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-DAT-02 duplicate")
            // Exact same data + markers twice
            wr(1, wr_item.async_fifo_data_in, 1,
               {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            wr(1, wr_item.async_fifo_data_in, 1,
               {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            wr(0);
            gap = $urandom_range(1, 8);
            repeat (gap + CDC_WAIT) rd(0);
            rd(1); rd(1); rd(0);
            repeat (CDC_WAIT) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-DAT-03", UVM_LOW)
        reset_both();
        repeat (100) begin
            if (!wr_item.randomize() with {sb_sys_rst == 1; async_fifo_wr_en == 1;})
                `uvm_fatal("RAND", "VR-DAT-03")
            wr(1, wr_item.async_fifo_data_in, 1,
               {wr_item.i_Data_Marker, wr_item.i_D2D_PHY_Marker, wr_item.i_Comp_Marker});
            wr(0);
            repeat (CDC_WAIT) rd(0);
            rd(1); rd(0);
            repeat (CDC_WAIT) wr(0);
        end
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_DATA_INTEGRITY_SEQUENCE_SVH
