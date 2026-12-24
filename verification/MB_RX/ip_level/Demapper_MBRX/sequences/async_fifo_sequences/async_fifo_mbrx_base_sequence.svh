`ifndef ASYNC_FIFO_MBRX_BASE_SEQUENCE_SVH
`define ASYNC_FIFO_MBRX_BASE_SEQUENCE_SVH

//=============================================================================
// MB_RX async FIFO - base sequence (all VPlan suites, run one after another)
//
// Normal suites pop only when >= 4 words are stored and the flags have settled.
// The VR-CHR-* suites break that rule on purpose (run_characterisation = 0 skips them).
//=============================================================================
class async_fifo_mbrx_base_sequence extends uvm_sequence #(uvm_sequence_item);

    `uvm_object_utils(async_fifo_mbrx_base_sequence)
    `uvm_declare_p_sequencer(async_fifo_mbrx_virtual_sequencer)

    localparam int DEPTH = 16;       // words
    localparam int WBITS = 128;      // bits per word

    int unsigned SETTLE = 3;         // idle read cycles that cover the flag crossing
    bit run_characterisation = 0;

    function new(string name = "async_fifo_mbrx_base_sequence");
        super.new(name);
    endfunction

    //------------------------------------------------------------------
    // One clock cycle on each side
    //------------------------------------------------------------------
    task wr(input bit en, input bit [WBITS-1:0] value = '0, input bit rstn = 1);
        async_fifo_mbrx_write_sequence s = async_fifo_mbrx_write_sequence::type_id::create("wr_s");
        s.enable = en;
        s.data = value;
        s.wr_rst_n = rstn;
        s.start(p_sequencer.wr_seqr);
    endtask

    task rd(input bit en, input bit rstn = 1);
        async_fifo_mbrx_read_sequence s = async_fifo_mbrx_read_sequence::type_id::create("rd_s");
        s.enable = en;
        s.rst_n = rstn;
        s.start(p_sequencer.rd_seqr);
    endtask

    //------------------------------------------------------------------
    // Helpers
    //------------------------------------------------------------------
    function bit [WBITS-1:0] rnd_word();
        return {$urandom, $urandom, $urandom, $urandom};
    endfunction

    task reset_both();
        fork
            begin
                repeat (4) wr(0, '0, 0);
                wr(0, '0, 1);
            end
            begin
                repeat (4) rd(0, 0);
                rd(0, 1);
            end
        join
    endtask

    // n random words, one per cycle, with optional random idle gaps
    task push(int n, int gap_max = 0);
        repeat (n) begin
            wr(1, rnd_word());
            repeat ($urandom_range(0, gap_max)) wr(0);
        end
        wr(0);
    endtask

    task settle();
        repeat (SETTLE) rd(0);
    endtask

    task pop();
        rd(1);
        rd(0);
    endtask

    task drain(int k);                                          // settle, then k single-pulse pops
        settle();
        repeat (k) begin
            pop();
            repeat (3) rd(0);
        end
    endtask

    // random concurrent traffic: each cycle is randomized with this.randomize()
    int occ;                            // words stored (tracked here)
    rand bit w_en, r_en;                // this cycle's write / pop request
    rand bit [WBITS-1:0] w_data;

    constraint c_write { if (occ >= DEPTH - 1) w_en == 0; }   // never reach 16 words
    constraint c_pop   { if (occ < 8) r_en == 0; }   // pop only with 2+ chunks stored

    task rand_window(int n);
        occ = 0;
        repeat (n) begin
            if (!this.randomize()) `uvm_fatal("RAND", "randomize failed")
            occ += int'(w_en) - 4 * int'(r_en);
            fork
                wr(w_en, w_data);
                rd(r_en);
            join
        end
        wr(0);
        rd(0);
        while (occ % 4 != 0) begin
            wr(1, rnd_word());
            occ++;
        end
        wr(0);
        drain(occ / 4);
    endtask

    //------------------------------------------------------------------
    // VPlan scenarios
    //------------------------------------------------------------------
    task body();
        bit [WBITS-1:0] v;
        bit [WBITS-1:0] pat [8] = '{ '0, '1, {16{8'h55}}, {16{8'hAA}},
                                     {1'b1, 127'b0}, 128'h1, {1'b0, {127{1'b1}}}, {{127{1'b1}}, 1'b0} };

        `uvm_info("VPLAN", "VR-RST-01", UVM_LOW)            // reset, then one chunk
        reset_both();
        push(4);
        drain(1);

        `uvm_info("VPLAN", "VR-RST-02", UVM_LOW)            // reset while full
        reset_both();
        push(DEPTH, 1);
        settle();
        reset_both();
        repeat (4) rd(1);
        rd(0);
        push(4);
        drain(1);

        `uvm_info("VPLAN", "VR-RST-03 (one-sided reset - diagnostic only)", UVM_LOW)
        reset_both();
        push(8, 1);
        settle();
        repeat (2) fork
            wr(0, '0, 0);
            rd(0, 1);
        join
        settle();
        drain(2);
        reset_both();
        push(8, 1);
        settle();
        repeat (2) fork
            wr(0, '0, 1);
            rd(0, 0);
        join
        settle();
        drain(2);
        reset_both();

        `uvm_info("VPLAN", "VR-WR-01", UVM_LOW)             // fill, blocked writes at full
        repeat (4) begin
            reset_both();
            push(DEPTH, 1);
            settle();
            repeat (3) wr(1, rnd_word());
            wr(0);
            drain(4);
        end

        repeat (10) begin
            reset_both();
            push(DEPTH, 1);
            settle();
            repeat (20) wr(1, rnd_word());
            wr(0);
            drain(4);
        end

        `uvm_info("VPLAN", "VR-RD-01", UVM_LOW)             // single chunk
        reset_both();
        push(4);
        drain(1);

        `uvm_info("VPLAN", "VR-RD-02", UVM_LOW)             // pops while empty
        repeat (6) begin
            reset_both();
            repeat (5) rd(1);
            rd(0);
            push(4);
            drain(1);
            repeat (5) rd(1);
            rd(0);
        end

        repeat (10) begin
            reset_both();
            repeat (5) rd(1);
            rd(0);
            push(4);
            drain(1);
            repeat (50) rd(1);
            rd(0);
        end

        `uvm_info("VPLAN", "VR-FLG-01", UVM_LOW)            // o_empty falls at the first word
        reset_both();
        repeat (4) begin
            push(1);
            settle();
        end
        pop();
        settle();

        `uvm_info("VPLAN", "VR-FLG-02", UVM_LOW)            // o_full at 16 words
        reset_both();

        repeat (20) begin
            push(DEPTH, 1);
            settle();
            drain(4);
        end

        `uvm_info("VPLAN", "VR-FLG-03", UVM_LOW)
        reset_both();
        rand_window(160);

        `uvm_info("VPLAN", "VR-DAT-01", UVM_LOW)            // boundary patterns, 2 chunks
        reset_both();
        repeat (8) begin
            for (int i = 0; i < 8; i++) begin
                wr(1, pat[i]);
                if (i % 4 == 3) begin
                    wr(0);
                    drain(1);
                end
            end
        end


        `uvm_info("VPLAN", "VR-DAT-02", UVM_LOW)            // byte order: byte k = k ^ 0xA5
        reset_both();
        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 16; j++) 
                v[8*j +: 8] = (16*i + j) ^ 8'hA5;
            wr(1, v);
        end
        wr(0);
        drain(1);

        `uvm_info("VPLAN", "VR-DAT-03", UVM_LOW)            // random chunks
        reset_both();
        repeat (100) begin
            push(4);
            drain(1);
        end

        `uvm_info("VPLAN", "VR-FC-01", UVM_LOW)             // concurrent traffic
        reset_both();
        rand_window(160);

        `uvm_info("VPLAN", "VR-WRP-01", UVM_LOW)            // 128 writes = 4 laps of the 32-word pointer
        reset_both();
        repeat (16) begin
            push(8, 1);
            drain(2);
            settle();
        end

        `uvm_info("VPLAN", "VR-OVF-01", UVM_LOW)            // overflow and underflow
        repeat (6) begin
            reset_both();
            push(DEPTH, 1);
            settle();
            repeat (3) wr(1, rnd_word());
            wr(0);
            drain(4);
            repeat (5) rd(1);
            rd(0);
        end

        `uvm_info("VPLAN", "VR-SIG-01", UVM_LOW)            // walking one / zero, 4 bits per chunk
        reset_both();

            repeat (4) begin
                for (int b = 0; b < WBITS; b += 4)
                    for (int pol = 0; pol < 2; pol++) begin
                        for (int k = 0; k < 4; k++) begin
                            v = '0;
                            v[b+k] = 1'b1;
                            wr(1, pol ? ~v : v);
                        end
                        wr(0);
                        drain(1);
                    end
            end

        `uvm_info("VPLAN", "VR-SIG-02", UVM_LOW)            // long random + reset/one-chunk repeats
        reset_both();
        rand_window(1000);
        repeat (20) begin
            reset_both();
            push(4);
            drain(1);
        end

        if (run_characterisation) begin                 

            `uvm_info("VPLAN", "VR-CHR-01 (pop with fewer than 4 words)", UVM_LOW)
            for (int n = 1; n <= 3; n++) begin
                reset_both();
                push(n);
                settle();
                pop();
                settle();
                push(4 - n);
                settle();
                push(4);
                drain(1);
            end

            `uvm_info("VPLAN", "VR-CHR-02 (back-to-back pops with one chunk)", UVM_LOW)
            reset_both();
            push(4);
            settle();
            rd(1);
            rd(1);
            rd(0);
            settle();
            push(4);
            drain(1);

            `uvm_info("VPLAN", "VR-CHR-03 (writes every cycle through the 16th word)", UVM_LOW)
            reset_both();
            repeat (DEPTH + 4) wr(1, rnd_word());
            wr(0);
            settle();
            drain(4);

            reset_both();
        end
    endtask

endclass
`endif // ASYNC_FIFO_MBRX_BASE_SEQUENCE_SVH
