`ifndef ASYNC_FIFO_MBRX_SCOREBOARD_SVH
`define ASYNC_FIFO_MBRX_SCOREBOARD_SVH

class async_fifo_mbrx_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(async_fifo_mbrx_scoreboard)

    localparam int DEPTH_WORDS = 16;
    localparam int CHUNK_WORDS = 4;

    typedef logic [127:0]      word_t;
    typedef logic [63:0][7:0]  chunk_t;

    uvm_tlm_analysis_fifo#(async_fifo_mbrx_sequence_item) sb_fifo_write;
    uvm_tlm_analysis_fifo#(async_fifo_mbrx_sequence_item) sb_fifo_read;

    int correct_count = 0, error_count = 0;
    int write_count = 0, pop_count = 0;


    semaphore q_lock;

    word_t  mem     [0:DEPTH_WORDS-1];
    int wr_cnt = 0, rd_cnt = 0;          // words written / consumed since reset

    function new(string name = "async_fifo_mbrx_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_fifo_write = new("sb_fifo_write", this);
        sb_fifo_read  = new("sb_fifo_read",  this);

        q_lock = new(1);

        foreach (mem[i]) begin
            mem[i]   = 'x;
        end
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            // ---------------- write domain ----------------
            begin
                async_fifo_mbrx_sequence_item w;
                forever begin
                    sb_fifo_write.get(w);

                    if (w.i_w_rstn === 1'b0) 
                        reset_write();
                    
                    else begin
                        evaluate_write(w);
                    end
                end
            end
            // ---------------- read domain -----------------
            begin
                async_fifo_mbrx_sequence_item r;
                forever begin
                    sb_fifo_read.get(r);

                    if (r.i_r_rstn === 1'b0) 
                        reset_read(r);
                    else begin
                        evaluate_read(r);
                    end
                end
            end
        join
    endtask


    function void reset_write();
        wr_cnt = 0;

        foreach (mem[i]) 
            mem[i] = '0;               // write reset clears the memory
    endfunction

    function void reset_read(async_fifo_mbrx_sequence_item r);
        rd_cnt = 0;
    endfunction

    task evaluate_write(async_fifo_mbrx_sequence_item w);
        q_lock.get();
        if (w.i_w_inc === 1'b1 && w.o_full === 1'b0) begin
            mem[wr_cnt % DEPTH_WORDS] = w.i_w_data;
            `uvm_info("SB_WRITE", $sformatf("slot=%0d data=%h", wr_cnt % DEPTH_WORDS, w.i_w_data), UVM_HIGH)
            wr_cnt++;
            write_count++;
        end
        q_lock.put();
    endtask

    task evaluate_read(async_fifo_mbrx_sequence_item r);
        chunk_t exp;

        q_lock.get();

        if (r.i_r_inc === 1'b1 && r.o_empty === 1'b0) begin
            for (int i = 0; i < CHUNK_WORDS; i++)
                for (int j = 0; j < 16; j++)
                    exp[i*16 + j] = mem[(rd_cnt + i) % DEPTH_WORDS][8*j +: 8];
            if (r.o_r_data === exp) begin
                correct_count++;
                `uvm_info("SB_POP", $sformatf("chunk@%0d OK", rd_cnt % DEPTH_WORDS), UVM_HIGH)
            end
            else begin
                error_count++;
                `uvm_error("ASYNC_FIFO_MBRX_SB",
                    $sformatf("Chunk mismatch at word %0d (slot %0d):\n  expected=%h\n  got     =%h",
                              rd_cnt, rd_cnt % DEPTH_WORDS, exp, r.o_r_data))
            end
            rd_cnt += CHUNK_WORDS;
            pop_count++;
        end
        q_lock.put();
    endtask

    function void report_phase(uvm_phase phase);
        string s;
        int total;
        string verdict;
        super.report_phase(phase);
        total   = correct_count + error_count;
        verdict = (error_count == 0 && correct_count > 0) ? "PASSED" :
                  (error_count == 0)                      ? "NO CHECKS RAN" : "FAILED";
        s = "\n==============================================================\n";
        s = {s, "          ASYNC FIFO MBRX - SCOREBOARD SUMMARY                \n"};
        s = {s, "==============================================================\n"};
        s = {s, $sformatf("  Checks total / correct / failed : %0d / %0d / %0d\n", total, correct_count, error_count)};
        s = {s, $sformatf("  Words written / chunks popped    : %0d / %0d\n", write_count, pop_count)};
        s = {s, $sformatf("  Model unread words (wr - rd)     : %0d\n", wr_cnt - rd_cnt)};
        s = {s, $sformatf("  RESULT                           : %s\n", verdict)};
        s = {s, "=============================================================="};
        `uvm_info("ASYNC_FIFO_MBRX_SB", s, UVM_LOW)
        if (error_count != 0)
            `uvm_error("ASYNC_FIFO_MBRX_SB", $sformatf("%0d scoreboard error(s) detected", error_count))
        else if (correct_count == 0)
            `uvm_warning("ASYNC_FIFO_MBRX_SB", "No data checks were performed - check monitor connections")
    endfunction

endclass

`endif // ASYNC_FIFO_MBRX_SCOREBOARD_SVH
