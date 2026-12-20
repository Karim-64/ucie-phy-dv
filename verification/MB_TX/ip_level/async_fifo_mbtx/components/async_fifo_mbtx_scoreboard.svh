`ifndef ASYNC_FIFO_MBTX_SCOREBOARD_SVH
`define ASYNC_FIFO_MBTX_SCOREBOARD_SVH

//=============================================================================
// async_fifo_mbtx_scoreboard  (same structure as async_fifo_sbrx_scoreboard)
//
//   * reference memory = FIFO_DEPTH words (queue[]) with wr_ptr / rd_ptr;
//   * snapshot_memory() freezes the memory once per simulation time step so a
//     read prediction uses the contents from before this step's writes;
//   * the DUT read output is registered: check the output first, then predict
//     the next one (data_out).
//
// Difference from the SBRX version: 4 locations of 64 bytes, pointers with a
// wrap bit, and the write accept condition is lp_valid & lp_irdy & wr_en & !FULL.
//=============================================================================
class async_fifo_mbtx_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(async_fifo_mbtx_scoreboard)

    localparam int FIFO_DEPTH = 4;
    localparam int PTR_W      = $clog2(FIFO_DEPTH) + 1;     // 3 bits (with wrap bit)

    uvm_tlm_analysis_fifo#(async_fifo_mbtx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo#(async_fifo_mbtx_sequence_item) sb_fifo_read;

    integer correct_count;
    integer error_count;

    async_fifo_mbtx_word_t queue   [0:FIFO_DEPTH-1];     // reference memory
    async_fifo_mbtx_word_t old_mem [0:FIFO_DEPTH-1];     // memory at the start of the time step
    async_fifo_mbtx_word_t data_out = '0;                // expected lp_data_Synch

    logic [PTR_W-1:0] wr_ptr = '0;
    logic [PTR_W-1:0] rd_ptr = '0;

    realtime last_sample_time;
    bit      snapshot_valid = 0;

    semaphore q_lock;


    function new(string name = "async_fifo_mbtx_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        sb_fifo_write = new("sb_fifo_write", this);
        sb_fifo_read  = new("sb_fifo_read", this);

        correct_count = 0;
        error_count   = 0;

        q_lock = new(1);

        // FIFO_DEPTH physical memory locations
        foreach (queue[i]) begin
            queue[i]   = 'x;
            old_mem[i] = 'x;
        end
    endfunction


    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction


    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        fork

            // Write domain
            begin
                forever begin

                    async_fifo_mbtx_sequence_item write_item;

                    sb_fifo_write.get(write_item);

                    `uvm_info("WRITE_ITEM",
                        $sformatf(
                            "rst=%b valid=%b irdy=%b wr_en=%b full=%b data=%h",
                            write_item.lclk_RST,
                            write_item.lp_valid,
                            write_item.lp_irdy,
                            write_item.wr_en,
                            write_item.FULL,
                            write_item.lp_data
                        ), UVM_HIGH)

                    // snapshot_memory();

                    if (write_item.lclk_RST === 1'b0) begin

                        reset_write();

                    end
                    else begin

                        // evaluate_scoreboard(write_item, null);

                        eval_write (write_item);

                    end

                    `uvm_info("SCOREBOARD_DEBUG",
                        $sformatf(
                            "time=%0t | wr_ptr=%b | rd_ptr=%b",
                            $time, wr_ptr, rd_ptr
                        ), UVM_HIGH)

                end
            end


            // Read domain
            begin
                forever begin

                    async_fifo_mbtx_sequence_item read_item;

                    sb_fifo_read.get(read_item);

                    `uvm_info("READ_ITEM",
                        $sformatf(
                            "rst=%b rd_en=%b empty=%b data_out=%h",
                            read_item.rst_n,
                            read_item.RD_EN,
                            read_item.EMPTY,
                            read_item.lp_data_Synch
                        ), UVM_HIGH)

                    // snapshot_memory();

                    if (read_item.rst_n === 1'b0)
                        reset_read();

                    // Check output before predicting the next registered output
                    check_fifo(read_item);

                    // if (read_item.rst_n === 1'b1)
                    //     evaluate_scoreboard(null, read_item);
                    if (read_item.rst_n === 1'b1)
                        eval_read (read_item);

                    `uvm_info("SCOREBOARD_DEBUG",
                        $sformatf(
                            "time=%0t | wr_ptr=%b | rd_ptr=%b | expected_out=%h",
                            $time, wr_ptr, rd_ptr, data_out
                        ), UVM_HIGH)

                end
            end

        join

    endtask


    // function void snapshot_memory();

    //     if (!snapshot_valid ||
    //         $realtime != last_sample_time) begin

    //         last_sample_time = $realtime;
    //         snapshot_valid   = 1;

    //         old_mem = queue;

    //     end

    // endfunction

    function void reset_write();
        wr_ptr = '0;
    endfunction

    function void reset_read();

        rd_ptr   = '0;
        data_out = '0;

    endfunction


    task eval_read (async_fifo_mbtx_sequence_item read_item);
        // Read domain

        if (read_item != null) begin
            q_lock.get();
            if (read_item.RD_EN === 1'b1) begin

                if (read_item.EMPTY === 1'b0) begin

                    // data_out = old_mem[rd_ptr[PTR_W-2:0]];
                    data_out = queue[rd_ptr[PTR_W-2:0]];

                    `uvm_info("SCOREBOARD_READ",
                        $sformatf(
                            "Read address=%0d expected_data=%h",
                            rd_ptr[PTR_W-2:0],
                            data_out
                        ), UVM_HIGH)

                    rd_ptr = rd_ptr + 1'b1;

                end

            end
            q_lock.put();
        end
    endtask

    task eval_write (async_fifo_mbtx_sequence_item write_item);
        // Write domain

        if (write_item != null) begin
            q_lock.get();
            if (write_item.lp_valid === 1'b1 &&
                write_item.lp_irdy  === 1'b1 &&
                write_item.wr_en    === 1'b1) begin

                if (write_item.FULL === 1'b0) begin

                    queue[wr_ptr[PTR_W-2:0]] = write_item.lp_data;

                    `uvm_info("SCOREBOARD_WRITE",
                        $sformatf(
                            "Write address=%0d data=%h",
                            wr_ptr[PTR_W-2:0],
                            write_item.lp_data
                        ), UVM_HIGH)

                    wr_ptr = wr_ptr + 1'b1;

                end
            end
            q_lock.put();
        end
    endtask

    function void check_fifo(
        async_fifo_mbtx_sequence_item read_item
    );

        if (read_item != null) begin

            if (read_item.lp_data_Synch === data_out) begin

                correct_count++;

                `uvm_info("SCOREBOARD_PASS",
                    $sformatf(
                        "Expected data_out=%h | Actual data_out=%h",
                        data_out,
                        read_item.lp_data_Synch
                    ), UVM_HIGH)

            end
            else begin

                error_count++;

                `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                    $sformatf(
                        "Read data mismatch: expected=%h, got=%h",
                        data_out,
                        read_item.lp_data_Synch
                    ))

            end

        end

    endfunction


    // function void evaluate_scoreboard(
    //     async_fifo_mbtx_sequence_item write_item,
    //     async_fifo_mbtx_sequence_item read_item
    // );

    //     // Write domain
    //     if (write_item != null) begin

    //         if (write_item.lp_valid === 1'b1 &&
    //             write_item.lp_irdy  === 1'b1 &&
    //             write_item.wr_en    === 1'b1) begin

    //             if (write_item.FULL === 1'b0) begin

    //                 queue[wr_ptr[PTR_W-2:0]] = write_item.lp_data;

    //                 `uvm_info("SCOREBOARD_WRITE",
    //                     $sformatf(
    //                         "Write address=%0d data=%h",
    //                         wr_ptr[PTR_W-2:0],
    //                         write_item.lp_data
    //                     ), UVM_HIGH)

    //                 wr_ptr = wr_ptr + 1'b1;

    //             end
    //         end

    //     end


    //     // Read domain
    //     if (read_item != null) begin

    //         if (read_item.RD_EN === 1'b1) begin

    //             if (read_item.EMPTY === 1'b0) begin

    //                 data_out = old_mem[rd_ptr[PTR_W-2:0]];

    //                 `uvm_info("SCOREBOARD_READ",
    //                     $sformatf(
    //                         "Read address=%0d expected_data=%h",
    //                         rd_ptr[PTR_W-2:0],
    //                         data_out
    //                     ), UVM_HIGH)

    //                 rd_ptr = rd_ptr + 1'b1;

    //             end

    //         end

    //     end

    // endfunction


    function void report_phase(uvm_phase phase);
        string s;
        string verdict;
        int    total;

        super.report_phase(phase);

        total   = correct_count + error_count;
        verdict = (error_count == 0 && correct_count > 0) ? "PASSED" :
                  (error_count == 0)                      ? "NO CHECKS RAN" :
                                                            "FAILED";

        s = "\n";
        s = {s, "==============================================================\n"};
        s = {s, "          ASYNC FIFO MBTX - SCOREBOARD SUMMARY                \n"};
        s = {s, "==============================================================\n"};
        s = {s, $sformatf("  Data checks total   : %0d\n", total)};
        s = {s, $sformatf("  Data checks correct : %0d\n", correct_count)};
        s = {s, $sformatf("  Data checks failed  : %0d\n", error_count)};
        s = {s, $sformatf("  Pass rate           : %5.1f %%\n",
                          total ? 100.0*correct_count/total : 0.0)};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  Reference model     : wr_ptr=%0d rd_ptr=%0d (words left = %0d)\n",
                          wr_ptr, rd_ptr, (wr_ptr - rd_ptr) & {PTR_W{1'b1}})};
        s = {s, "--------------------------------------------------------------\n"};
        s = {s, $sformatf("  RESULT              : %s\n", verdict)};
        s = {s, "=============================================================="};

        `uvm_info("ASYNC_FIFO_MBTX_SCOREBOARD", s, UVM_LOW)

        if (error_count != 0)
            `uvm_error("ASYNC_FIFO_MBTX_SCOREBOARD",
                $sformatf("%0d scoreboard error(s) detected", error_count))
        else if (correct_count == 0)
            `uvm_warning("ASYNC_FIFO_MBTX_SCOREBOARD",
                "No data checks were performed - check the monitor/analysis connections")
    endfunction

endclass

`endif // ASYNC_FIFO_MBTX_SCOREBOARD_SVH
