`ifndef ASYNC_FIFO_MBTX_BASE_SEQUENCE_SVH
`define ASYNC_FIFO_MBTX_BASE_SEQUENCE_SVH

// MB_TX async FIFO (depth 4, 64-byte words). Same style as the SBRX base sequence:
// wr()/rd() = one clock of the write (lclk) / read (MB_CLK) domain.
// ASSUMED helper sequences (adapt names/fields to your env):
//   async_fifo_mbtx_write_sequence : fields enable(wr_en), data, wr_rst_n(lclk_RST), valid, irdy
//   async_fifo_mbtx_read_sequence  : fields enable(RD_EN), rst_n
// ASSUMED virtual sequencer: p_sequencer.wr_seqr / p_sequencer.rd_seqr
// ASSUMED item fields for randomization: lclk_RST, wr_en, lp_data, rst_n, RD_EN
// Read timing: after the last write wait >=4 read cycles (2-flop sync + flag) before the
// first rd(1); lp_data_Synch is valid the cycle AFTER an accepted read.
class async_fifo_mbtx_base_sequence extends uvm_sequence #(uvm_sequence_item);

    `uvm_object_utils(async_fifo_mbtx_base_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbtx_virtual_sequencer)

    localparam int DEPTH     = 4;
    localparam int WORD_BITS = 512;


    function new(string name = "async_fifo_mbtx_base_sequence");
        super.new(name);
    endfunction

    // One write-domain cycle. valid/irdy default to 1 (wr_en is the qualifier under test)
    task wr(input bit en,
            input async_fifo_mbtx_word_t value = '0,
            input bit rstn = 1,
            input bit valid = 1,
            input bit irdy  = 1);
        async_fifo_mbtx_write_sequence s;
        s = async_fifo_mbtx_write_sequence::type_id::create("write_sequence");
        s.enable = en;
        s.data   = value;
        s.wr_rst_n = rstn;
        s.valid  = valid;
        s.irdy   = irdy;
        s.start(p_sequencer.wr_seqr);
    endtask

    // One read-domain cycle
    task rd(input bit en, input bit rstn = 1);
        async_fifo_mbtx_read_sequence s;
        s = async_fifo_mbtx_read_sequence::type_id::create("read_sequence");
        s.enable = en;
        s.rst_n  = rstn;
        s.start(p_sequencer.rd_seqr);
    endtask

    // Reset both domains
    task reset_both();
        fork
            begin 
                repeat (4) 
                    wr(0, '0, 0); 
                    wr(0, '0, 1); 
            end
            begin 
                repeat (4) 
                    rd(0, 0);     
                    rd(0, 1);     
            end
        join
    endtask

    // Randomized accepted-write word
    task wr_rand(output async_fifo_mbtx_word_t v, input string tag);
        async_fifo_mbtx_sequence_item it = async_fifo_mbtx_sequence_item::type_id::create("it");
        if (!it.randomize() with {lclk_RST == 1; wr_en == 1;})
            `uvm_fatal("RAND", tag)
        v = it.lp_data;
        wr(1, v);
    endtask

    // Fill FIFO with n random words
    task fill(input int n, input string tag);
        async_fifo_mbtx_word_t v;
        repeat (n) 
            wr_rand(v, tag);

        wr(0);
    endtask

    // Wait for synchronized flags, then pop n words, then one idle cycle
    task drain(input int n);
        repeat (4) rd(0);
        repeat (n) rd(1);
        rd(0);
    endtask

    // Random concurrent write/read window
    task rand_window(input int n, input int wr_pct = 50, input int rd_pct = 50);
        async_fifo_mbtx_sequence_item wi = async_fifo_mbtx_sequence_item::type_id::create("wi");
        async_fifo_mbtx_sequence_item ri = async_fifo_mbtx_sequence_item::type_id::create("ri");
        repeat (n) begin
            if (!wi.randomize() with {lclk_RST == 1; wr_en dist {1 := wr_pct, 0 := 100-wr_pct};})
                `uvm_fatal("RAND", "rand_window write")
            if (!ri.randomize() with {rst_n == 1; RD_EN dist {1 := rd_pct, 0 := 100-rd_pct};})
                `uvm_fatal("RAND", "rand_window read")
            fork
                wr(wi.wr_en, wi.lp_data);
                rd(ri.RD_EN);
            join
        end

        wr(0);

        repeat (4) 
            rd(0);
        
        repeat (DEPTH+1) 
            rd(1);   // flush whatever is left, then blocked reads
    
        rd(0);
    endtask

    // All VPlan scenarios run sequentially in body(). Comment out any block to skip it.
    task body();
        async_fifo_mbtx_sequence_item wr_item;
        async_fifo_mbtx_sequence_item rd_item;
        async_fifo_mbtx_word_t value, v;
        int unsigned gap, hold_cycles;
        bit [WORD_BITS-1:0]    flat;                // flat view for bit/byte indexing
        bit [7:0] data = 8'b1;

        wr_item = async_fifo_mbtx_sequence_item::type_id::create("wr_item");
        rd_item = async_fifo_mbtx_sequence_item::type_id::create("rd_item");

        //======================================================
        // AF-01: RESET AND INITIALIZATION
        //======================================================

        // VR-RST-01: first word passes after coordinated reset
        `uvm_info("VPLAN", "Running VR-RST-01", UVM_LOW)
        reset_both();
        wr(1, {16{32'h1111_2222}}); 
        wr(0);
        drain(1);

        // VR-RST-02: reset a full FIFO, old words must be discarded
        `uvm_info("VPLAN", "Running VR-RST-02", UVM_LOW)

        reset_both(); // reset first
        
        // ---------------------- Write First ----------------------
        repeat (DEPTH) // make write equal to number of depth (making the fifo full)
            wr(1, {16{32'hAAAA_AAAA}});

        wr(0); // Disable en

        // Then making sure the wr_ptr transfers to the read domain 
        repeat (4) 
            rd(0);


        reset_both(); // Reseting so the fifo drains it data, Empty should be high

        // Trying to read, expected that no read req is accepted
        repeat (DEPTH) 
            rd(1); 
        
        rd(0);            // nothing to read after flush

        // Write one time
        wr(1, {16{32'hCCCC_CCCC}}); 
        wr(0);

        drain(1); // drain it (read it with syncronized flag)

        // VR-RST-03: 8 occupancy/reset/enable combinations
        `uvm_info("VPLAN", "Running VR-RST-03", UVM_LOW)
        for (int i = 0; i < 8; i++) begin

            reset_both(); // Reset First

            fill((i % DEPTH) + 1, "VR-RST-03 write"); // Try all combinations of occupancies ex fifo with one word, two words etc.. 

            gap = $urandom_range(0, 3);

            // Hold for random number of gaps between each iteration
            repeat (gap) 
                fork 
                    wr(0); 
                    rd(0); 
                join

            if (i == 0)       
                hold_cycles = 1;
            else if (i == 1)  
                hold_cycles = 4;
            else if (i == 2)  
                hold_cycles = 8;
            else              
                hold_cycles = $urandom_range(1, 8);


            // All combinations of Wr_en and Read_En with the reset asserted
            // {we_en, rd_en} = 2'b00
            // {we_en, rd_en} = 2'b01
            // {we_en, rd_en} = 2'b10
            // {we_en, rd_en} = 2'b11

            repeat (hold_cycles) 
                fork
                    wr(i[1], '1, 0);                // enables asserted while in reset
                    rd(i[2], 0);
                join


            fork 
                wr(0, '0, 1); 
                rd(0, 1); 
            join

            repeat (DEPTH) 
                rd(1); // Should be blocked, no read after reset

            rd(0);        // old data stays discarded

            wr(1, {16{32'h5555_5555}}); 
            wr(0);

            drain(1);
        end

        // VR-RST-04: pulse train
        `uvm_info("VPLAN", "Running VR-RST-04", UVM_LOW)
        reset_both();
        for (int i = 0; i < 3; i++) begin
            hold_cycles = (i == 0) ? 1 : (i == 1) ? 3 : 20;
            repeat (hold_cycles) 
                fork 
                    wr(0, '0, 0); 
                    rd(0, 0); 
                join

            fork 
                wr(0, '0, 1); 
                rd(0, 1); 
            join
        end

        // VR-RST-05: independent resets -- DIAGNOSTIC ONLY (separate lclk_RST / rst_n)
        `uvm_info("VPLAN", "Running VR-RST-05", UVM_LOW)
        reset_both();

        // Write Two words with 1 idle gap (en = 0)
        wr(1, {16{32'h1111_2222}}); 
        wr(1, {16{32'hAAAA_AAAA}}); 

        wr(0);
        
        // wait for write ptr
        repeat (4) rd(0);

        repeat (2) // write-side reset only
            fork 
                wr(0, '0, 0); 
                rd(0, 1);
             join   
        // one idle gap
        fork 
            wr(0, '0, 1); 
            rd(0, 1); 
        join

    
        wr(1, {16{32'hBBBB_BBBB}}); // write one word
        wr(0);


        drain(2); // read 2, only one should be read and the other is blocked

        reset_both();

        // Same thing for the read reset

        wr(1, {16{32'h5555_5555}}); 
        wr(1, {16{32'h6666_6666}}); 
        wr(0);


        repeat (4) rd(0);

        repeat (2) // read-side reset only
            fork 
                wr(0, '0, 1); 
                rd(0, 0); 
            join   
        fork 
            wr(0, '0, 1); 
            rd(0, 1); 
        join

        drain(2);

        `uvm_info("VR-RST-05", "Asymmetric resets require diagnostic review; no global-flush guarantee", UVM_LOW)

        //======================================================
        // AF-02: WRITE INTERFACE (lp_valid & lp_irdy & wr_en & !FULL)
        //======================================================

        `uvm_info("VPLAN", "Running VR-WR-01", UVM_LOW)

        reset_both();

        wr(1, {16{32'hFFFF_DEAD}});

        wr(0);

        wr(1, {16{32'h1234_5678}});
        wr(1, {16{32'h0FED_CBA9}});

        drain(3); // FIFOs Words should be read in order

        // Sync the ptr
        repeat (4) 
            wr(0);

        // VR-WR-02: each qualifier alone blocks the write
        `uvm_info("VPLAN", "Running VR-WR-02", UVM_LOW)
        reset_both();

        // All combinations of valid, irdy, wr_en, only one should be stored at q = 7 or 3'b111
        for (int q = 0; q < 8; q++) begin           // q = {valid, irdy, wr_en}
            wr(q[0], {16{32'hDEAD_0000 + q}}, 1, q[2], q[1]);
        end

        wr(0);
        drain(1);  // only q==7 may have been stored

        // Sync Ptr
        repeat (4) wr(0);

        // VR-WR-03: attempts while FULL and across full release
        `uvm_info("VPLAN", "Running VR-WR-03", UVM_LOW)
        repeat (8) begin
            reset_both();
            fill(DEPTH, "VR-WR-03 fill");           // full
            wr(0);                                  // full=1, wr_en=0
            wr(1, {16{32'hDEAD_BEEF}});             // full=1, wr_en=1 (blocked)
            repeat (6) begin
                if (!wr_item.randomize() with {lclk_RST == 1; wr_en dist {0 := 40, 1 := 60};})
                    `uvm_fatal("RAND", "VR-WR-03 backpressure")
                wr(wr_item.wr_en, wr_item.lp_data);
            end
            wr(0);
            fork
                begin 
                    repeat (8) 
                        wr(1, {16{32'h3333_3333}}); 
                    wr(0); 
                end
                begin 
                    repeat (4) rd(0); 
                    rd(1); 
                    rd(0); 
                    repeat (4) rd(0); 
                end
            join
            drain(DEPTH + 1);
        end

        // VR-WR-04: random burst lengths, partial drain, refill
        `uvm_info("VPLAN", "Running VR-WR-04", UVM_LOW)
        repeat (12) begin
            reset_both();
            
            hold_cycles = $urandom_range(1, 10);
            repeat (hold_cycles) begin
                if (!wr_item.randomize() with {lclk_RST == 1; wr_en dist {0 := 30, 1 := 70};})
                    `uvm_fatal("RAND", "VR-WR-04")
                wr(wr_item.wr_en, wr_item.lp_data);
            end

            wr(0);

            // sync wr_ptr
            repeat (4) rd(0);

            rd(1); 
            rd(0);                           // partial drain

            //sync rd_ptr
            repeat (4) wr(0);

            wr_rand(v, "VR-WR-04 refill");
            wr(1, ~v);

            wr(0);
            
            drain(DEPTH);
            
            repeat (4) wr(0);
        end

        fill(50, "VR-WR-04 write");
        repeat (4) rd(0);

        //======================================================
        // AF-03: READ INTERFACE (registered output, 1-cycle latency)
        //======================================================

        `uvm_info("VPLAN", "Running VR-RD-01", UVM_LOW)
        reset_both();

        wr(1, {16{32'hDEAD_BEEF}}); 
        wr(0);

        drain(1);
        repeat (2) rd(0);                           // output holds

        repeat (2) rd(0, 0);                        // output cleared by rst_n
        rd(0, 1); 
        repeat (2) rd(0);

        `uvm_info("VPLAN", "Running VR-RD-02", UVM_LOW)
        reset_both();

        fork
            begin 
                repeat (2) 
                    wr(0); 
                wr(1, {16{32'hABCD_0123}}); 
                wr(0); 
            end
            begin 
                repeat (7) 
                    rd(1); 
                rd(0); 
            end      // blocked, then first legal read
        join

        `uvm_info("VPLAN", "Running VR-RD-03", UVM_LOW)
        repeat (12) begin
            reset_both();
            fill($urandom_range(1, 4), "VR-RD-03 write");

            // Sync ptr
            repeat (4) rd(0);

            repeat (DEPTH + 2) rd(1);               // hold through empty
            rd(0);

            rand_window(6);
        end

        `uvm_info("VPLAN", "Running VR-RD-04", UVM_LOW)
        repeat (12) begin
            reset_both();

            repeat (5) begin
                if (!rd_item.randomize() with {rst_n == 1;}) `uvm_fatal("RAND", "VR-RD-04 empty")
                rd(rd_item.RD_EN);
            end

            rd(0);

            fill(1, "VR-RD-04 fill");

            // sync ptrs
            repeat (4) rd(0);

            repeat (7) begin
                if (!rd_item.randomize() with {rst_n == 1;}) `uvm_fatal("RAND", "VR-RD-04 random read")
                rd(rd_item.RD_EN);
            end

            repeat (4) rd(1);
            rd(0);
        end

        // VR-RD-05: controller-style single-cycle RD_EN pulse, data used the next cycle
        `uvm_info("VPLAN", "Running VR-RD-05", UVM_LOW)
        repeat (10) begin
            reset_both();

            fill(DEPTH, "VR-RD-05 fill");

            repeat (4) rd(0);
            
            repeat (DEPTH) begin 
                rd(1); 
                rd(0); 
                rd(0); 
            end
        end

        //======================================================
        // AF-04: FLAGS + SYNCHRONIZATION
        //======================================================

        `uvm_info("VPLAN", "Running VR-FLG-01", UVM_LOW)     // EMPTY behaviour
        reset_both();

        wr(1, {16{32'h1111_1111}}); 
        wr(0);

        // sync ptr
        repeat (4) rd(0);


        wr(1, {16{32'h2222_2222}});
        wr(0);

        // sync ptr
        repeat (4) rd(0);

        // two reads then idle 
        rd(1); 
        rd(1); 
        rd(0);

        // sync ptr
        repeat (4) wr(0);

        `uvm_info("VPLAN", "Running VR-FLG-02", UVM_LOW)     // FULL behaviour (depth 4)
        reset_both();
        repeat (DEPTH) wr(1, {16{32'h1111_1111}});
        wr(0);
        drain(DEPTH);
        repeat (4) wr(0);

        `uvm_info("VPLAN", "Running VR-FLG-03", UVM_LOW)     // deassert latency
        repeat (4) begin
            reset_both();

            wr(1, {16{32'h1111_1111}}); 
            wr(0);

            repeat (5) rd(0);                       // observe EMPTY deassert latency

            rd(1); 
            rd(0);

            repeat (5) wr(0);

            repeat (DEPTH) 
                wr(1, {16{32'hAAAA_AAAA}});
            wr(0);
        
            repeat (5) rd(0);

            // free one slot from full
            rd(1); 
            rd(0);                           

            repeat (5) wr(0);                       // observe FULL deassert latency

            drain(DEPTH - 1);

            repeat (5) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-FLG-04", UVM_LOW)
        reset_both();
        rand_window(160);

        //======================================================
        // AF-05: 512-BIT DATA INTEGRITY
        //======================================================

        `uvm_info("VPLAN", "Running VR-DAT-01", UVM_LOW)
        reset_both();
        repeat (10) begin
            for (int i = 0; i < 6; i++) begin
                case (i)
                    0: value = '0;
                    1: value = '1;
                    2: value = {1'b1, {(WORD_BITS-1){1'b0}}};
                    3: value = {{(WORD_BITS-1){1'b0}}, 1'b1};
                    4: value = {1'b0, {(WORD_BITS-1){1'b1}}};
                    5: value = {{(WORD_BITS-1){1'b1}}, 1'b0};
                endcase

                wr(1, value);
                if (i % 3 == 0) wr(1, ~value);

                wr(0);

                drain((i % 3 == 0) ? 2 : 1);
                
                repeat (4) wr(0);
            end
        end


        `uvm_info("VPLAN", "Running VR-DAT-02", UVM_LOW)
        reset_both();
        repeat (12) begin
            wr_rand(v, "VR-DAT-02 duplicate");
            wr(1, v);                               // exact same data twice
            wr(0);
            gap = $urandom_range(1, 8);

            repeat (gap) rd(0);

            drain(2);
            
            repeat (4) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-DAT-03", UVM_LOW)
        reset_both();
        repeat (100) begin
            wr_rand(v, "VR-DAT-03"); wr(0);
            drain(1);
            repeat (4) wr(0);
        end

        // VR-DAT-04: byte-order check: every byte distinct
        `uvm_info("VPLAN", "Running VR-DAT-04", UVM_LOW)
        reset_both();
        for (int b = 0; b < 64; b++) value[b*8 +: 8] = b[7:0] ^ 8'hA5;
        wr(1, value); wr(0);
        drain(1);

        //======================================================
        // AF-06: FLOW CONTROL
        //======================================================

        `uvm_info("VPLAN", "Running VR-FC-01", UVM_LOW)
        repeat (8) begin
            reset_both();
            repeat (3) rd(1); 
            rd(0);                // empty, blocked reads

            fill(2, "VR-FC-01");

            repeat (DEPTH) begin
                if (!wr_item.randomize() with {lclk_RST == 1;}) `uvm_fatal("RAND", "VR-FC-01 blocked")
                wr(wr_item.wr_en, wr_item.lp_data);
            end
            wr(0);

            drain(DEPTH);
        end

        `uvm_info("VPLAN", "Running VR-FC-02", UVM_LOW)
        reset_both();
        repeat (160) begin
            if (!wr_item.randomize() with {lclk_RST == 1; wr_en dist {0 := 40, 1 := 60};})
                `uvm_fatal("RAND", "VR-FC-02 write")
            if (!rd_item.randomize() with {rst_n == 1; RD_EN dist {0 := 45, 1 := 55};})
                `uvm_fatal("RAND", "VR-FC-02 read")
            fork
                wr(wr_item.wr_en, wr_item.lp_data);
                rd(rd_item.RD_EN);
            join
            gap = $urandom_range(0, 2);
            repeat (gap) 
                fork 
                    wr(0); 
                    rd(0); 
                join
        end

        fork 
            wr(0); 
            rd(0); 
        join
        drain(DEPTH + 1);

        //======================================================
        // AF-07: POINTER WRAP-AROUND (3-bit pointers, depth 4)
        //======================================================

        `uvm_info("VPLAN", "Running VR-WRP-01", UVM_LOW)
        reset_both();
        repeat (16) begin
            fill(DEPTH, "VR-WRP-01");               // fill

            repeat (4) rd(0);

            rd(1); 
            rd(1); 
            rd(0);                    // partial drain

            repeat (4) wr(0);

            fill(2, "VR-WRP-01 refill");

            drain(DEPTH);

            repeat (4) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-WRP-02", UVM_LOW)
        reset_both();
        repeat (50) begin                           // >= 12 laps of the 8-state pointer
            wr_rand(v, "VR-WRP-02"); wr(0);
            drain(1);
            repeat (4) wr(0);
        end

        //======================================================
        // AF-08: OVERFLOW / UNDERFLOW
        //======================================================

        `uvm_info("VPLAN", "Running VR-OVF-01", UVM_LOW)
        repeat (6) begin
            reset_both();
            fill(DEPTH, "VR-OVF-01");
            repeat (3) begin
                wr_rand(v, "VR-OVF-01 blocked write");   // writes to a full FIFO
            end
            wr(0);
            repeat (4) rd(0);

            repeat (DEPTH) rd(1);

            repeat (5) rd(1);                       // post-drain empty attempts
            rd(0);
        end

        `uvm_info("VPLAN", "Running VR-OVF-02", UVM_LOW)
        reset_both();
        repeat (10) rd(1);                          // initial underflow attempts

        rd(0);

        wr(1, {16{32'h1111_1111}}); 
        wr(1, {16{32'h2222_2222}});

        repeat (10) wr_rand(v, "VR-OVF-02 blocked write");

        wr(0);
        repeat (4) rd(0);

        repeat (DEPTH + 10) rd(1);

        rd(0);
        
        rand_window(200);

        //======================================================
        // AF-09: REGRESSION / SIGN-OFF
        //======================================================

        `uvm_info("VPLAN", "Running VR-SIG-02", UVM_LOW)    // walking one / zero over 512 bits
        reset_both();
        for (int i = 0; i < WORD_BITS; i++) begin
            flat = '0; flat[i] = 1'b1;              // walking one (flat 512-bit index)
            value = flat;
            wr(1, value); wr(0);
            drain(1);
            repeat (4) wr(0);
            value = ~flat;                          // walking zero
            wr(1, value); wr(0);
            drain(1);
            repeat (4) wr(0);
        end

        `uvm_info("VPLAN", "Running VR-SIG-03", UVM_LOW)
        reset_both();
        rand_window(100);

        `uvm_info("VPLAN", "Running VR-SIG-04", UVM_LOW)
        reset_both();
        rand_window(1000);
        repeat (20) begin                           // 4-write / 4-read bursts
            reset_both();
            fill(DEPTH, "VR-SIG-04 burst");
            drain(DEPTH);
        end

        // //======================================================
        // // AF-10: CDC/TIMING -- UNDER REVIEW (clock ratios/phases set in tb_top/run.do,
        // // static CDC review of the gray pointer crossing cannot be done by a sequence)
        // //======================================================
        // `uvm_info("VPLAN", "VR-CDC-*: rerun VR-FLG-04 / VR-SIG-03 at 1:1, 1:2, 1:4, 2:1, 4:1, 3:7, 7:3 ratios", UVM_LOW)
    endtask

endclass
`endif // ASYNC_FIFO_MBTX_BASE_SEQUENCE_SVH
