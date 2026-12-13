`ifndef ASYNC_FIFO_MBRX_SUBSCRIBER_SVH
`define ASYNC_FIFO_MBRX_SUBSCRIBER_SVH

//=============================================================================
// async_fifo_mbrx_subscriber
// Functional coverage for the MB_RX asynchronous FIFO.
//   * write/read reset modes
//   * write request / blocked write (o_full)
//   * pop request / blocked pop (o_empty)
//   * occupancy (0..16 words), chunk index and pointer wrap
//   * data patterns, including walking one/zero over 128 bits
//=============================================================================
class async_fifo_mbrx_subscriber extends uvm_subscriber #(async_fifo_mbrx_sequence_item);

    `uvm_component_utils(async_fifo_mbrx_subscriber)

    uvm_tlm_analysis_fifo #(async_fifo_mbrx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo #(async_fifo_mbrx_sequence_item) sb_fifo_read;

    async_fifo_mbrx_sequence_item cov_tr;
    bit wr_rst = 1, rd_rst = 1;
    bit [3:0] wr_ptr = 0;          // word index 0..15
    bit [1:0] rd_chunk = 0;        // chunk index 0..3
    int       occ = 0;             // modelled unread words (0..16)
    int unsigned wr_burst = 0, rd_burst = 0;
    int unsigned wr_blocked_streak = 0, rd_blocked_streak = 0;
    int unsigned write_samples = 0, read_samples = 0;
    int unsigned accepted_writes = 0, accepted_reads = 0;
    int unsigned blocked_writes = 0, blocked_reads = 0;
    int unsigned simultaneous_samples = 0;

    realtime last_write_time, last_read_time;
    bit write_seen = 0, read_seen = 0;
    int data_kind = 6;
    int walking_bit = 0;
    bit data_is_readback = 0;

    function bit wr_req();
        return (cov_tr.i_w_inc === 1'b1);
    endfunction

    function bit rd_req();
        return (cov_tr.i_r_inc === 1'b1);
    endfunction

    // Oldest word of the 64-byte head chunk (bytes 0..15).
    function async_fifo_mbrx_word_t chunk_word(async_fifo_mbrx_chunk_t chunk, int idx);
        async_fifo_mbrx_word_t w;
        for (int j = 0; j < (W_D_SIZE/8); j++)
            w[8*j +: 8] = chunk[idx*(W_D_SIZE/8) + j];
        return w;
    endfunction

    covergroup write_cg;
        option.per_instance = 1;

        cp_write_reset: coverpoint cov_tr.i_w_rstn {
            bins asserted = {0};
            bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_write_operation: coverpoint {cov_tr.i_w_inc, cov_tr.o_full}
            iff (cov_tr.i_w_rstn === 1'b1) {
            bins idle_not_full = {2'b00};
            bins idle_full     = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_full: coverpoint cov_tr.o_full
            iff (cov_tr.i_w_rstn === 1'b1) {
            bins low = {0};
            bins high = {1};
            bins rise = (0 => 1);
            bins fall = (1 => 0);
        }

        cp_write_burst: coverpoint wr_burst
            iff (cov_tr.i_w_rstn === 1'b1 && wr_req()) {
            bins one = {1};
            bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]};
            bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint wr_blocked_streak
            iff (cov_tr.i_w_rstn === 1'b1 && wr_req() && cov_tr.o_full === 1'b1) {
            bins one = {1};
            bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]};
            bins ten_plus = {[10:$]};
        }

        cp_write_ptr: coverpoint wr_ptr
            iff (cov_tr.i_w_rstn === 1'b1 && wr_req() && cov_tr.o_full === 1'b0) {
            bins states[] = {[0:15]};
            bins wrap = (15 => 0);
        }
    endgroup

    covergroup read_cg;
        option.per_instance = 1;

        cp_read_reset: coverpoint cov_tr.i_r_rstn {
            bins asserted = {0}; bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_read_operation: coverpoint {cov_tr.i_r_inc, cov_tr.o_empty}
            iff (cov_tr.i_r_rstn === 1'b1) {
            bins idle_nonempty = {2'b00};
            bins idle_empty    = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_empty: coverpoint cov_tr.o_empty
            iff (cov_tr.i_r_rstn === 1'b1) {
            bins low = {0};
            bins high = {1};
            bins rise = (0 => 1);
            bins fall = (1 => 0);
        }

        cp_read_burst: coverpoint rd_burst
            iff (cov_tr.i_r_rstn === 1'b1 && rd_req()) {
            bins one = {1};
            bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]};
            bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint rd_blocked_streak
            iff (cov_tr.i_r_rstn === 1'b1 && rd_req() && cov_tr.o_empty === 1'b1) {
            bins one = {1};
            bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]};
            bins ten_plus = {[10:$]};
        }

        cp_chunk_ptr: coverpoint rd_chunk
            iff (cov_tr.i_r_rstn === 1'b1 && rd_req() && cov_tr.o_empty === 1'b0) {
            bins states[] = {[0:3]};
            bins wrap = (3 => 0);
        }
    endgroup

    covergroup reset_cg;
        option.per_instance = 1;

        cp_reset_mode: coverpoint {wr_rst, rd_rst} {
            bins coordinated_reset = {2'b00};
            bins write_only_reset  = {2'b01};
            bins read_only_reset   = {2'b10};
            bins normal_operation  = {2'b11};
        }
    endgroup

    covergroup occupancy_cg;
        option.per_instance = 1;

        cp_occupancy: coverpoint occ {
            bins empty       = {0};
            bins partial[]   = {[1:15]};
            bins full        = {16};
            bins underflow   = {[-16:-1]};
        }
    endgroup

    covergroup data_cg;
        option.per_instance = 1;

        cp_direction: coverpoint data_is_readback {
            bins accepted_write = {0};
            bins readback       = {1};
        }

        cp_pattern: coverpoint data_kind {
            bins zero         = {0};
            bins ones         = {1};
            bins pattern_55   = {2};
            bins pattern_aa   = {3};
            bins walking_one  = {4};
            bins walking_zero = {5};
            bins other        = {6};
        }
        direction_x_pattern: cross cp_direction, cp_pattern;
    endgroup

    covergroup walking_cg;
        option.per_instance = 1;

        cp_direction: coverpoint data_is_readback {
            bins write_word = {0};
            bins read_word = {1};
        }

        cp_type: coverpoint data_kind {
            bins walking_one  = {4};
            bins walking_zero = {5};
        }

        cp_bit: coverpoint walking_bit {
            bins bit_position[] = {[0:W_D_SIZE-1]};
        }

        walking_cross: cross cp_direction, cp_type, cp_bit;
    endgroup

    function new(string name = "async_fifo_mbrx_subscriber",
                 uvm_component parent = null);
        super.new(name, parent);
        write_cg     = new();
        read_cg      = new();
        reset_cg     = new();
        occupancy_cg = new();
        data_cg      = new();
        walking_cg   = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_fifo_write = new("sb_fifo_write", this);
        sb_fifo_read  = new("sb_fifo_read", this);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            begin
                async_fifo_mbrx_sequence_item t;
                forever begin
                    sb_fifo_write.get(t);
                    write(t);
                end
            end
            begin
                async_fifo_mbrx_sequence_item t;
                forever begin
                    sb_fifo_read.get(t);
                    write_rd(t);
                end
            end
        join
    endtask

    virtual function void write(async_fifo_mbrx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_MBRX_COV", "Null write transaction")
            return;
        end

        cov_tr = t;
        write_samples++;
        wr_rst = t.i_w_rstn;

        if (!wr_rst) begin
            wr_ptr = 0;
            wr_burst = 0;
            wr_blocked_streak = 0;
            occ = 0;
        end
        else begin
            if (wr_req()) wr_burst++;
            else          wr_burst = 0;

            if (wr_req() && t.o_full) begin
                blocked_writes++;
                wr_blocked_streak++;
            end
            else wr_blocked_streak = 0;

            if (wr_req() && !t.o_full) begin
                accepted_writes++;
                wr_ptr++;
                occ++;
                sample_data(t.i_w_data, 0);
            end
        end

        write_cg.sample();
        reset_cg.sample();
        occupancy_cg.sample();

        if (read_seen && $realtime == last_read_time)
            simultaneous_samples++;
        last_write_time = $realtime;
        write_seen = 1;
    endfunction

    function void write_rd(async_fifo_mbrx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_MBRX_COV", "Null read transaction")
            return;
        end

        cov_tr = t;
        read_samples++;
        rd_rst = t.i_r_rstn;

        if (!rd_rst) begin
            rd_chunk = 0;
            rd_burst = 0;
            rd_blocked_streak = 0;
            occ = 0;
        end
        else begin
            if (rd_req()) rd_burst++;
            else          rd_burst = 0;

            if (rd_req() && t.o_empty) begin
                blocked_reads++;
                rd_blocked_streak++;
            end
            else rd_blocked_streak = 0;

            if (rd_req() && !t.o_empty) begin
                accepted_reads++;
                for (int i = 0; i < CHUNK_WORDS; i++)
                    sample_data(chunk_word(t.o_r_data, i), 1);
                occ -= CHUNK_WORDS;
                rd_chunk++;
            end
        end

        read_cg.sample();
        reset_cg.sample();
        occupancy_cg.sample();

        if (write_seen && $realtime == last_write_time)
            simultaneous_samples++;
        last_read_time = $realtime;
        read_seen = 1;
    endfunction

    function void sample_data(async_fifo_mbrx_word_t word, bit is_readback);
        data_is_readback = is_readback;
        data_kind = 6;
        walking_bit = 0;

        if (word === '0)
            data_kind = 0;

        else if (word === '1)
            data_kind = 1;

        else if (word === {(W_D_SIZE/8){8'h55}})
            data_kind = 2;

        else if (word === {(W_D_SIZE/8){8'hAA}})
            data_kind = 3;

        else if (!$isunknown(word) && $countones(word) == 1) begin
            data_kind = 4;
            for (int b = 0; b < (W_D_SIZE/8); b++)
                for (int k = 0; k < 8; k++)
                    if (word[8*b + k])
                        walking_bit = b*8 + k;
        end
        else if (!$isunknown(word) && $countones(word) == W_D_SIZE-1) begin
            data_kind = 5;
            for (int b = 0; b < (W_D_SIZE/8); b++)
                for (int k = 0; k < 8; k++)
                    if (!word[8*b + k])
                        walking_bit = b*8 + k;
        end

        data_cg.sample();
        if (data_kind == 4 || data_kind == 5)
            walking_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        string s;
        super.report_phase(phase);

        s = "\n";
        s = {s, "==============================================================\n"};
        s = {s, "          ASYNC FIFO MBRX - TRAFFIC SUMMARY (COVERAGE)        \n"};
        s = {s, "==============================================================\n"};
        s = {s, $sformatf("  %-28s | %10s | %10s\n", "", "WRITE (i_w_clk)", "READ (i_r_clk)")};
        s = {s, "  -----------------------------+------------+-----------\n"};
        s = {s, $sformatf("  %-28s | %10d | %10d\n", "Samples seen",     write_samples,   read_samples)};
        s = {s, $sformatf("  %-28s | %10d | %10d\n", "Accepted",         accepted_writes, accepted_reads)};
        s = {s, $sformatf("  %-28s | %10d | %10d\n", "Blocked (FULL/EMPTY)", blocked_writes, blocked_reads)};
        s = {s, "  -----------------------------+------------+-----------\n"};
        s = {s, $sformatf("  %-28s | %0d\n", "Simultaneous wr/rd samples", simultaneous_samples)};
        // Cumulative over the whole run and across resets; not the live occupancy.
        s = {s, $sformatf("  %-28s | %0d\n", "Cumulative wr-4*rd (incl. resets)",
                          int'(accepted_writes) - 4*int'(accepted_reads))};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  write accept rate : %5.1f %%   read accept rate : %5.1f %%\n",
                          write_samples ? 100.0*accepted_writes/write_samples : 0.0,
                          read_samples  ? 100.0*accepted_reads /read_samples  : 0.0)};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  write_cg     : %6.2f %%\n", write_cg.get_inst_coverage())};
        s = {s, $sformatf("  read_cg      : %6.2f %%\n", read_cg.get_inst_coverage())};
        s = {s, $sformatf("  reset_cg     : %6.2f %%\n", reset_cg.get_inst_coverage())};
        s = {s, $sformatf("  occupancy_cg : %6.2f %%\n", occupancy_cg.get_inst_coverage())};
        s = {s, $sformatf("  data_cg      : %6.2f %%\n", data_cg.get_inst_coverage())};
        s = {s, $sformatf("  walking_cg   : %6.2f %%\n", walking_cg.get_inst_coverage())};
        s = {s, "=============================================================="};

        `uvm_info("ASYNC_FIFO_MBRX_COV", s, UVM_LOW)
    endfunction

endclass : async_fifo_mbrx_subscriber

`endif // ASYNC_FIFO_MBRX_SUBSCRIBER_SVH
