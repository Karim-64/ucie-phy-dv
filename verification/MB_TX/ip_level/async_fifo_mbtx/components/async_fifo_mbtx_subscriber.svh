`ifndef ASYNC_FIFO_MBTX_SUBSCRIBER_SVH
`define ASYNC_FIFO_MBTX_SUBSCRIBER_SVH

//=============================================================================
// async_fifo_mbtx_subscriber
// Functional coverage for the MB-TX asynchronous FIFO.
//   * write/read reset modes
//   * qualified write / blocked write
//   * read / blocked read
//   * pointer wrap (depth 4 -> 3-bit pointers)
//   * data patterns, including walking one/zero over DATA_WIDTH*8 bits
//=============================================================================
class async_fifo_mbtx_subscriber extends uvm_subscriber #(async_fifo_mbtx_sequence_item);

    `uvm_component_utils(async_fifo_mbtx_subscriber)

    uvm_tlm_analysis_fifo #(async_fifo_mbtx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo #(async_fifo_mbtx_sequence_item) sb_fifo_read;

    async_fifo_mbtx_sequence_item cov_tr;
    bit wr_rst = 1, rd_rst = 1;
    bit [2:0] wr_ptr = 0, rd_ptr = 0;
    bit read_pending = 0;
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

    // Qualified write request: all three enables high.
    function bit wr_req();
        return (cov_tr.lp_valid === 1'b1) &&
               (cov_tr.lp_irdy  === 1'b1) &&
               (cov_tr.wr_en    === 1'b1);
    endfunction

    covergroup write_cg;
        option.per_instance = 1;

        cp_write_reset: coverpoint cov_tr.lclk_RST {
            bins asserted = {0};
            bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_write_qual: coverpoint {cov_tr.lp_valid, cov_tr.lp_irdy, cov_tr.wr_en}
            iff (cov_tr.lclk_RST === 1'b1) {
            bins all_low        = {3'b000};
            bins valid_only     = {3'b100};
            bins irdy_only      = {3'b010};
            bins wen_only       = {3'b001};
            bins valid_irdy     = {3'b110};
            bins valid_wen      = {3'b101};
            bins irdy_wen       = {3'b011};
            bins all_high       = {3'b111};
        }

        cp_write_operation: coverpoint
            {cov_tr.lp_valid & cov_tr.lp_irdy & cov_tr.wr_en, cov_tr.FULL}
            iff (cov_tr.lclk_RST === 1'b1) {
            bins idle_not_full = {2'b00};
            bins idle_full     = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_full: coverpoint cov_tr.FULL
            iff (cov_tr.lclk_RST === 1'b1) {
            bins low = {0}; 
            bins high = {1};
            bins rise = (0 => 1); 
            bins fall = (1 => 0);
        }

        cp_write_burst: coverpoint wr_burst
            iff (cov_tr.lclk_RST === 1'b1 && wr_req()) {
            bins one = {1}; 
            bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]}; 
            bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint wr_blocked_streak
            iff (cov_tr.lclk_RST === 1'b1 && wr_req() && cov_tr.FULL === 1'b1) {
            bins one = {1}; 
            bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]}; 
            bins ten_plus = {[10:$]};
        }

        cp_write_ptr: coverpoint wr_ptr
            iff (cov_tr.lclk_RST === 1'b1 && wr_req() && cov_tr.FULL === 1'b0) {
            bins states[] = {[0:7]};
            bins wrap = (7 => 0);
        }
    endgroup

    covergroup read_cg;
        option.per_instance = 1;

        cp_read_reset: coverpoint cov_tr.rst_n {
            bins asserted = {0}; bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_read_operation: coverpoint
            {cov_tr.RD_EN, cov_tr.EMPTY}
            iff (cov_tr.rst_n === 1'b1) {
            bins idle_nonempty = {2'b00};
            bins idle_empty    = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_empty: coverpoint cov_tr.EMPTY
            iff (cov_tr.rst_n === 1'b1) {
            bins low = {0}; 
            bins high = {1};
            bins rise = (0 => 1); 
            bins fall = (1 => 0);
        }

        cp_read_burst: coverpoint rd_burst
            iff (cov_tr.rst_n === 1'b1 && cov_tr.RD_EN === 1'b1) {
            bins one = {1}; 
            bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]}; 
            bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint rd_blocked_streak
            iff (cov_tr.rst_n === 1'b1 && cov_tr.RD_EN === 1'b1 && cov_tr.EMPTY === 1'b1) {
            bins one = {1}; 
            bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]}; 
            bins ten_plus = {[10:$]};
        }

        cp_read_ptr: coverpoint rd_ptr
            iff (cov_tr.rst_n === 1'b1 && cov_tr.RD_EN === 1'b1 && cov_tr.EMPTY === 1'b0) {
            bins states[] = {[0:7]};
            bins wrap = (7 => 0);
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
            bins bit_position[] = {[0:DATA_WIDTH*8-1]};
        }

        walking_cross: cross cp_direction, cp_type, cp_bit;
    endgroup

    function new(string name = "async_fifo_mbtx_subscriber",
                 uvm_component parent = null);
        super.new(name, parent);
        write_cg   = new();
        read_cg    = new();
        reset_cg   = new();
        data_cg    = new();
        walking_cg = new();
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
                async_fifo_mbtx_sequence_item t;
                forever begin
                    sb_fifo_write.get(t);
                    write(t);
                end
            end
            begin
                async_fifo_mbtx_sequence_item t;
                forever begin
                    sb_fifo_read.get(t);
                    write_rd(t);
                end
            end
        join
    endtask

    virtual function void write(async_fifo_mbtx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_MBTX_COV", "Null write transaction")
            return;
        end

        cov_tr = t;
        write_samples++;
        wr_rst = t.lclk_RST;

        if (!wr_rst) begin
            wr_ptr = 0;
            wr_burst = 0;
            wr_blocked_streak = 0;
        end
        else begin
            if (wr_req()) wr_burst++;
            else          wr_burst = 0;

            if (wr_req() && t.FULL) begin
                blocked_writes++;
                wr_blocked_streak++;
            end
            else wr_blocked_streak = 0;

            if (wr_req() && !t.FULL) begin
                accepted_writes++;
                wr_ptr++;
                sample_data(t.lp_data, 0);
            end
        end

        write_cg.sample();
        reset_cg.sample();

        if (read_seen && $realtime == last_read_time)
            simultaneous_samples++;
        last_write_time = $realtime;
        write_seen = 1;
    endfunction

    function void write_rd(async_fifo_mbtx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_MBTX_COV", "Null read transaction")
            return;
        end

        cov_tr = t;
        read_samples++;
        rd_rst = t.rst_n;

        if (!rd_rst) begin
            rd_ptr = 0;
            rd_burst = 0;
            rd_blocked_streak = 0;
            read_pending = 0;
        end
        else begin
            if (read_pending)
                sample_data(t.lp_data_Synch, 1);

            read_pending = (t.RD_EN && !t.EMPTY);

            if (t.RD_EN) rd_burst++;
            else         rd_burst = 0;

            if (t.RD_EN && t.EMPTY) begin
                blocked_reads++;
                rd_blocked_streak++;
            end
            else rd_blocked_streak = 0;

            if (read_pending) begin
                accepted_reads++;
                rd_ptr++;
            end
        end

        read_cg.sample();
        reset_cg.sample();

        if (write_seen && $realtime == last_write_time)
            simultaneous_samples++;
        last_read_time = $realtime;
        read_seen = 1;
    endfunction

    function void sample_data(async_fifo_mbtx_word_t word, bit is_readback);
        data_is_readback = is_readback;
        data_kind = 6;
        walking_bit = 0;

        if (word === '0)
            data_kind = 0;

        else if (word === '1)
            data_kind = 1;

        else if (word === {DATA_WIDTH{8'h55}})
            data_kind = 2;

        else if (word === {DATA_WIDTH{8'hAA}})
            data_kind = 3;

        else if (!$isunknown(word) && $countones(word) == 1) begin
            data_kind = 4;
            for (int b = 0; b < DATA_WIDTH; b++)
                for (int k = 0; k < 8; k++)
                    if (word[b][k]) 
                        walking_bit = b*8 + k;
        end
        else if (!$isunknown(word) && $countones(word) == DATA_WIDTH*8-1) begin
            data_kind = 5;
            for (int b = 0; b < DATA_WIDTH; b++)
                for (int k = 0; k < 8; k++)
                    if (!word[b][k]) 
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
        s = {s, "          ASYNC FIFO MBTX - TRAFFIC SUMMARY (COVERAGE)        \n"};
        s = {s, "==============================================================\n"};
        s = {s, $sformatf("  %-28s | %10s | %10s\n", "", "WRITE (lclk)", "READ (MB_CLK)")};
        s = {s, "  -----------------------------+------------+-----------\n"};
        s = {s, $sformatf("  %-28s | %100d | %100d\n", "Samples seen",     write_samples,   read_samples)};
        s = {s, $sformatf("  %-28s | %100d | %100d\n", "Accepted",         accepted_writes, accepted_reads)};
        s = {s, $sformatf("  %-28s | %100d | %100d\n", "Blocked (FULL/EMPTY)", blocked_writes, blocked_reads)};
        s = {s, "  -----------------------------+------------+-----------\n"};
        s = {s, $sformatf("  %-28s | %0d\n", "Simultaneous wr/rd samples", simultaneous_samples)};
        s = {s, $sformatf("  %-28s | %0d\n", "Words still in FIFO (wr-rd)",
                          int'(accepted_writes) - int'(accepted_reads))};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  write accept rate : %5.1f %%   read accept rate : %5.1f %%\n",
                          write_samples ? 100.0*accepted_writes/write_samples : 0.0,
                          read_samples  ? 100.0*accepted_reads /read_samples  : 0.0)};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  write_cg   : %6.2f %%\n", write_cg.get_inst_coverage())};
        s = {s, $sformatf("  read_cg    : %6.2f %%\n", read_cg.get_inst_coverage())};
        s = {s, $sformatf("  reset_cg   : %6.2f %%\n", reset_cg.get_inst_coverage())};
        s = {s, $sformatf("  data_cg    : %6.2f %%\n", data_cg.get_inst_coverage())};
        s = {s, $sformatf("  walking_cg : %6.2f %%\n", walking_cg.get_inst_coverage())};
        s = {s, "=============================================================="};

        `uvm_info("ASYNC_FIFO_MBTX_COV", s, UVM_LOW)
    endfunction

endclass : async_fifo_mbtx_subscriber

`endif // ASYNC_FIFO_MBTX_SUBSCRIBER_SVH
