`ifndef ASYNC_FIFO_SBRX_SUBSCRIBER_SVH
`define ASYNC_FIFO_SBRX_SUBSCRIBER_SVH

class async_fifo_sbrx_subscriber extends uvm_subscriber #(async_fifo_sbrx_sequence_item);

    `uvm_component_utils(async_fifo_sbrx_subscriber)

    uvm_tlm_analysis_fifo #(async_fifo_sbrx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo #(async_fifo_sbrx_sequence_item) sb_fifo_read;

    async_fifo_sbrx_sequence_item cov_tr;
    bit wr_rst = 1, rd_rst = 1;
    bit [P_SIZE-1:0] wr_ptr = 0, rd_ptr = 0;
    bit [2:0] marker_val = 3'b000;
    bit marker_is_read = 0;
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

  
    covergroup write_cg;
        option.per_instance = 1;

        cp_write_reset: coverpoint cov_tr.sb_sys_rst {
            bins asserted = {0};
            bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_write_operation: coverpoint
            {cov_tr.async_fifo_wr_en, cov_tr.async_fifo_full}
            iff (cov_tr.sb_sys_rst === 1'b1) {
            bins idle_not_full = {2'b00};
            bins idle_full     = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_full: coverpoint cov_tr.async_fifo_full
            iff (cov_tr.sb_sys_rst === 1'b1) {
            bins low = {0}; bins high = {1};
            bins rise = (0 => 1); bins fall = (1 => 0);
        }

        cp_write_burst: coverpoint wr_burst
            iff (cov_tr.sb_sys_rst === 1'b1 && cov_tr.async_fifo_wr_en === 1'b1) {
            bins one = {1}; bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]}; bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint wr_blocked_streak
            iff (cov_tr.sb_sys_rst === 1'b1 &&
                 cov_tr.async_fifo_wr_en === 1'b1 &&
                 cov_tr.async_fifo_full === 1'b1) {
            bins one = {1}; bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]}; bins ten_plus = {[10:$]};
        }

     
        cp_write_ptr: coverpoint wr_ptr
            iff (cov_tr.sb_sys_rst === 1'b1 &&
                 cov_tr.async_fifo_wr_en === 1'b1 &&
                 cov_tr.async_fifo_full === 1'b0) {
            bins q0   = {[0:31]};
            bins q1   = {[32:63]};
            bins q2   = {[64:95]};
            bins q3   = {[96:127]};
            bins wrap = (127 => 0);
        }
    endgroup


    covergroup read_cg;
        option.per_instance = 1;

        cp_read_reset: coverpoint cov_tr.sys_rst {
            bins asserted = {0}; bins released = {1};
            bins assert_edge  = (1 => 0);
            bins release_edge = (0 => 1);
        }

        cp_read_operation: coverpoint
            {cov_tr.async_fifo_rd_en, cov_tr.async_fifo_empty}
            iff (cov_tr.sys_rst === 1'b1) {
            bins idle_nonempty = {2'b00};
            bins idle_empty    = {2'b01};
            bins accepted      = {2'b10};
            bins blocked       = {2'b11};
        }

        cp_empty: coverpoint cov_tr.async_fifo_empty
            iff (cov_tr.sys_rst === 1'b1) {
            bins low = {0}; bins high = {1};
            bins rise = (0 => 1); bins fall = (1 => 0);
        }

        cp_read_burst: coverpoint rd_burst
            iff (cov_tr.sys_rst === 1'b1 && cov_tr.async_fifo_rd_en === 1'b1) {
            bins one = {1}; bins two = {2};
            bins three_to_five = {[3:5]};
            bins six_to_ten = {[6:10]}; bins more_than_ten = {[11:$]};
        }

        cp_blocked_streak: coverpoint rd_blocked_streak
            iff (cov_tr.sys_rst === 1'b1 &&
                 cov_tr.async_fifo_rd_en === 1'b1 &&
                 cov_tr.async_fifo_empty === 1'b1) {
            bins one = {1}; bins two_to_four = {[2:4]};
            bins five_to_nine = {[5:9]}; bins ten_plus = {[10:$]};
        }

        cp_read_ptr: coverpoint rd_ptr
            iff (cov_tr.sys_rst === 1'b1 &&
                 cov_tr.async_fifo_rd_en === 1'b1 &&
                 cov_tr.async_fifo_empty === 1'b0) {
            bins q0   = {[0:31]};
            bins q1   = {[32:63]};
            bins q2   = {[64:95]};
            bins q3   = {[96:127]};
            bins wrap = (127 => 0);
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
            bins walking_one  = {4};
            bins walking_zero = {5};
            bins other        = {6};
        }
        direction_x_pattern: cross cp_direction, cp_pattern;
    endgroup

    covergroup walking_cg;
        option.per_instance = 1;

        cp_direction: coverpoint data_is_readback {
            bins write_word = {0}; bins read_word = {1};
        }

        cp_type: coverpoint data_kind {
            bins walking_one  = {4};
            bins walking_zero = {5};
        }

        cp_bit: coverpoint walking_bit {
            bins bit_position[] = {[0:DATA_WIDTH-1]};
        }

        walking_cross: cross cp_direction, cp_type, cp_bit;
    endgroup

    covergroup marker_cg;
        option.per_instance = 1;

        cp_dir: coverpoint marker_is_read {
            bins write_side = {0};
            bins read_side  = {1};
        }

        cp_markers: coverpoint marker_val {
            bins all_combos[] = {[0:7]};
        }

        dir_x_markers: cross cp_dir, cp_markers;
    endgroup

   
    function new(string name = "async_fifo_sbrx_subscriber",
                 uvm_component parent = null);
        super.new(name, parent);
        write_cg   = new();
        read_cg    = new();
        reset_cg   = new();
        data_cg    = new();
        walking_cg = new();
        marker_cg  = new();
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
                async_fifo_sbrx_sequence_item t;
                forever begin
                    sb_fifo_write.get(t);
                    write(t);
                end
            end
            begin
                async_fifo_sbrx_sequence_item t;
                forever begin
                    sb_fifo_read.get(t);
                    write_rd(t);
                end
            end
        join
    endtask

    virtual function void write(async_fifo_sbrx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_SBRX_COV", "Null write transaction")
            return;
        end

        cov_tr = t;
        write_samples++;
        wr_rst = t.sb_sys_rst;

        if (!wr_rst) begin
            wr_ptr = 0;
            wr_burst = 0;
            wr_blocked_streak = 0;
        end
        else begin
            if (t.async_fifo_wr_en) wr_burst++;
            else                    wr_burst = 0;

            if (t.async_fifo_wr_en && t.async_fifo_full) begin
                blocked_writes++;
                wr_blocked_streak++;
            end
            else wr_blocked_streak = 0;

            if (t.async_fifo_wr_en && !t.async_fifo_full) begin
                accepted_writes++;
                wr_ptr++;
                sample_data(t.async_fifo_data_in, 0);
                marker_is_read = 0;
                marker_val = {t.i_Data_Marker, t.i_D2D_PHY_Marker, t.i_Comp_Marker};
                marker_cg.sample();
            end
        end

        write_cg.sample();
        reset_cg.sample();

        if (read_seen && $realtime == last_read_time)
            simultaneous_samples++;
        last_write_time = $realtime;
        write_seen = 1;
    endfunction

    function void write_rd(async_fifo_sbrx_sequence_item t);
        if (t == null) begin
            `uvm_error("FIFO_SBRX_COV", "Null read transaction")
            return;
        end

        cov_tr = t;
        read_samples++;
        rd_rst = t.sys_rst;

        if (!rd_rst) begin
            rd_ptr = 0;
            rd_burst = 0;
            rd_blocked_streak = 0;
        end
        else begin
            if (t.async_fifo_rd_en) rd_burst++;
            else                    rd_burst = 0;

            if (t.async_fifo_rd_en && t.async_fifo_empty) begin
                blocked_reads++;
                rd_blocked_streak++;
            end
            else rd_blocked_streak = 0;

            // 0-cycle combinational read: sample readback data & markers on same edge
            if (t.async_fifo_rd_en && !t.async_fifo_empty) begin
                accepted_reads++;
                rd_ptr++;
                sample_data(t.async_fifo_data_out, 1);
                marker_is_read = 1;
                marker_val = {t.o_Data_Marker, t.o_D2D_PHY_Marker, t.o_Comp_Marker};
                marker_cg.sample();
            end
        end

        read_cg.sample();
        reset_cg.sample();

        if (write_seen && $realtime == last_write_time)
            simultaneous_samples++;
        last_read_time = $realtime;
        read_seen = 1;
    endfunction

  
    function void sample_data(logic [DATA_WIDTH-1:0] word, bit is_readback);
        data_is_readback = is_readback;
        data_kind = 6;
        walking_bit = 0;

        if (word === '0)                                  data_kind = 0;
        else if (word === '1)                             data_kind = 1;
        else if (word === 64'h5555_5555_5555_5555)        data_kind = 2;
        else if (word === 64'hAAAA_AAAA_AAAA_AAAA)        data_kind = 3;
        else if (!$isunknown(word) && $countones(word) == 1) begin
            data_kind = 4;
            for (int i = 0; i < DATA_WIDTH; i++)
                if (word[i]) walking_bit = i;
        end
        else if (!$isunknown(word) && $countones(word) == DATA_WIDTH-1) begin
            data_kind = 5;
            for (int i = 0; i < DATA_WIDTH; i++)
                if (!word[i]) walking_bit = i;
        end

        data_cg.sample();
        if (data_kind == 4 || data_kind == 5)
            walking_cg.sample();
    endfunction

 
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

endclass : async_fifo_sbrx_subscriber

`endif // ASYNC_FIFO_SBRX_SUBSCRIBER_SVH
