`ifndef ASYNC_FIFO_SBRX_RESET_SEQUENCE_SVH
`define ASYNC_FIFO_SBRX_RESET_SEQUENCE_SVH

class async_fifo_sbrx_reset_sequence extends async_fifo_sbrx_base_sequence;

    `uvm_object_utils(async_fifo_sbrx_reset_sequence)

    function new(string name = "async_fifo_sbrx_reset_sequence");
        super.new(name);
    endfunction

    task body();
        async_fifo_sbrx_sequence_item wr_item;
        int unsigned gap, hold_cycles;

        wr_item = async_fifo_sbrx_sequence_item::type_id::create("wr_item");

        //======================================================
        // AF-01: RESET AND INITIALIZATION
        //======================================================

        // VR-RST-01: after coordinated reset the first word must pass.
        `uvm_info("VPLAN", "Running VR-RST-01", UVM_LOW)
        reset_both();
        wr(1, 64'h1111_2222_3333_4444); wr(0);
        repeat (4) rd(0);
        rd(1); rd(0);

        // VR-RST-02: reset a full FIFO and reject reads of old words.
        `uvm_info("VPLAN", "Running VR-RST-02", UVM_LOW)
        reset_both();
        wr(1, 64'hAAAA_AAAA_AAAA_AAAA);
        wr(1, 64'hBBBB_BBBB_BBBB_BBBB); wr(0);
        repeat (4) rd(0);
        reset_both();
        repeat (3) rd(1); rd(0); // No valid reads after flush
        wr(1, 64'hCCCC_CCCC_CCCC_CCCC); wr(0);
        repeat (4) rd(0);
        rd(1); rd(0);

        // VR-RST-03: 8 occupied/reset/enable
        // Occupancy alternates 1 and 2. Reset-overlap enables cover 00,10,01,11.
        `uvm_info("VPLAN", "Running VR-RST-03", UVM_LOW)
        for (int i = 0; i < 8; i++) begin
            reset_both();
            repeat ((i % 2) + 1) begin
                if (!wr_item.randomize() with {
                    sb_sys_rst == 1; async_fifo_wr_en == 1;
                }) `uvm_fatal("RAND", "VR-RST-03 write")
                wr(1, wr_item.async_fifo_data_in);
            end
            wr(0);
            gap = $urandom_range(0, 3);
            repeat (gap) fork wr(0); rd(0); join

            // Active-low coordinated reset wins over any asserted enables.
            // Include short, medium and longer pulses.
            if (i == 0)       hold_cycles = 1;
            else if (i == 1)  hold_cycles = 4;
            else if (i == 2)  hold_cycles = 8;
            else              hold_cycles = $urandom_range(1, 8);
            repeat (hold_cycles) begin
                fork
                    wr(i[1], '0, 0);
                    rd(i[2], 0);
                join
            end
            fork wr(0, '0, 1); rd(0, 1); join
            repeat (3) rd(1); rd(0); // Old data stays logically discarded
            wr(1, 64'h5555_5555_5555_5555); wr(0);
            repeat (4) rd(0);
            rd(1); rd(0);
        end

        // VR-RST-04: three-pulse train followed by busy/idle resets.
        `uvm_info("VPLAN", "Running VR-RST-04", UVM_LOW)
        reset_both();
        // Consecutive 3-pulse train (no recovery traffic between pulses).
        for (int i = 0; i < 3; i++) begin
            if (i == 0)      hold_cycles = 1;
            else if (i == 1) hold_cycles = 3;
            else             hold_cycles = 20;
            repeat (hold_cycles) fork wr(0, '0, 0); rd(0, 0); join
            fork wr(0, '0, 1); rd(0, 1); join
        end

        // VR-RST-05: independent resets are DIAGNOSTIC ONLY.
        `uvm_info("VPLAN", "Running VR-RST-05", UVM_LOW)
        reset_both();
        wr(1, 64'h1111_2222_3333_4444);
        wr(1, 64'hAAAA_AAAA_AAAA_AAAA); wr(0);
        repeat (4) rd(0);
        repeat (2) fork wr(0, '0, 0); rd(0, 1); join
        fork wr(0, '0, 1); rd(0, 1); join
        wr(1, 64'hBBBB_BBBB_BBBB_BBBB); wr(0); // Physical overwrite possible
        repeat (4) rd(0);
        rd(1); rd(0);
        reset_both();
        wr(1, 64'h5555_5555_5555_5555);
        wr(1, 64'h6666_6666_6666_6666); wr(0);
        repeat (4) rd(0);
        repeat (2) fork wr(0, '0, 1); rd(0, 0); join
        fork wr(0, '0, 1); rd(0, 1); join
        repeat (4) rd(0);
        rd(1); rd(0);
        `uvm_info("VR-RST-05", "Asymmetric resets require diagnostic review; no global-flush guarantee", UVM_LOW)
    endtask

endclass
`endif // ASYNC_FIFO_SBRX_RESET_SEQUENCE_SVH
